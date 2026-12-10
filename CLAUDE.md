# Signal 1984 — VR Tactile Narrative Mystery (Godot 4 / Meta Quest 2)

Rules for EVERY session on this project. Read them before writing code.

## English-first
**Signal 1984 is an English-language game released on Meta Quest 2.** All story content, dialogue, in-world text (teletype, notes, labels), `.tres` data, code, comments, commit messages and repo docs are written in English. Other languages come later through Dialogic translations. Character names stay Polish without diacritics (Marek, Nowak, Tomek, Ewa, Orlowo). `tools/checks/check_project.py` and the post-edit hook reject Polish characters in content files.

## Project memory and working rules
1. **At the start of every session**, read `docs/ROADMAP.md` (*Status*); the SessionStart hook injects it as well. Work only within the current milestone. Record out-of-scope ideas in the ROADMAP instead of building them.
2. **Story canon** is `docs/GAME_DESIGN_DOCUMENT.md`. Take frequencies, timeline/tape/task IDs, variables and ending conditions only from there. Never invent story facts in code or `.tres`; propose a GDD change first.
3. **Workflow:** follow `docs/AGENT_WORKFLOW.md`. Run milestone work with the `/milestone` skill: plan → implement (specialist agents) → `tools/validate.sh` → review → log.
4. **Definition of done:** `tools/validate.sh` passes (static checks always; the Godot import and GUT stages too when the binary is available), the reviewer agents report no blocking findings, and the ROADMAP is updated (checkboxes + *Session log* row).
5. **Git:** commit only as `DawidSkora <dawid.skora26@gmail.com>` (author and committer). The `guard_git.py` hook enforces this. Commit or push only when the user asks.
6. Plugins in `addons/` are installed by the user by hand. If a task needs a missing plugin, stop and point to the right step in `SETUP.md`.

## Stack and platform
- **Engine:** Godot 4.3+ (the project is developed on **4.7.2**), GDScript only (no C#, no self-written GDExtension).
- **Platform:** Meta Quest 2: Android, `arm64-v8a`, OpenXR (`godot-openxr-vendors`).
- **Renderer:** `Mobile`. Never `Forward+` or `Compatibility`.
- **Plugins** (in `addons/`, installed by hand, see `SETUP.md`):
  - `godot-xr-tools`: player, hands, movement, pickup, `XRToolsInteractableHinge` / `XRToolsInteractableSlider`, buttons, snap zones, `Viewport2Din3D`.
  - `dialogic` (Dialogic 2): radio conversation timelines and story variables.
  - `godot-openxr-vendors`: the Meta OpenXR loader.
  - `gut`: unit tests (development only).

## Performance budget (critical): stable 72 FPS on the XR2
- No real-time dynamic shadows. Bake the lighting (LightmapGI) or use `light_bake_mode = Static`, with `shadow_enabled = false`.
- No heavy transparency/refraction shaders. No SSR, SSAO, SDFGI, volumetric fog or post-processing.
- MSAA 3D 2x; no TAA/FXAA. ETC2/ASTC textures.
- Use rigid bodies only where they are essential (a loose object to throw). Knobs, sliders and buttons use xr-tools mechanisms, not physics.
- Don't use `_process` / `_physics_process` when a signal will do. Never poll state every frame.
- Physics ticks = 72, matched to the headset refresh rate.
- Draw calls: share materials, use texture atlases, and MultiMesh for repeated objects.

## Code economy
- **Do not duplicate `godot-xr-tools` or `dialogic` features.** Don't write your own grab/pickup, player movement, teleport, knob rotation, slider, button, snap zone, 3D UI, dialogue system, story-variable system or XR initialization (`StartXR`). Our scripts are *components* attached to plugin nodes and connected through signals.
- **Max ~200 lines per `.gd` file.** If a file grows past that, split it into smaller components.
- **Data-driven:** content lives in `Resource` files (`.tres`) under `src/resources/<kind>/` (`days/`, `tapes/`, `tuners/`). Code holds no story, timeline IDs or day numbers.
- Scripts must parse **without the plugins installed**. Export plugin nodes as `Node3D`/`Node` and connect with `connect(&"signal_name", ...)` after a `has_signal()` check. Only `src/core/dialogue_bridge.gd` touches Dialogic (runtime lookup of `/root/Dialogic`).

## Communication: EventBus
- All devices talk through the `GameEvents` autoload (`src/autoload/game_events.gd`). It holds signals only: no logic, no state.
- Devices hold no references to each other. Direct `@export` references are allowed only inside one prefab (e.g. `RadioTuner` → the hinge of the same radio).
- Example flow: hinge → `RadioTuner` → `GameEvents.frequency_changed` → `DayManager` (checks `DayConfig`) → `GameEvents.radio_transmission_requested` → `DialogueBridge` → Dialogic → `GameEvents.radio_transmission_ended` → `DayManager`.
- New signal: add it to `game_events.gd` with `@warning_ignore("unused_signal")` and a short comment.
- Interaction IDs (`StringName`): `radio_tuned`, `transmission:<timeline_id>`, `tape:<tape_id>`, `clue:<id>` and `key:<id>` (optional clues), maintenance task IDs from GDD §8, and other snake_case IDs of your own.

## State and saving
- `GameState` (autoload) holds progression (day index, completed interactions, flags) in `user://savegame.save` (`ConfigFile`). Bump `SAVE_VERSION` whenever the format changes.
- Story variables: see the next section. They are shared between Dialogic and `GameState.flags`.

## Story variables (consistent across Dialogic 2 and GameState)
Each variable has the same name, type and default in *Dialogic → Variables* and in `GameState.flags`. Full description and per-day deltas: GDD §5.

| Variable | Type | Default | Range |
|---|---|---|---|
| `current_day` | int | 1 | 1–7 (set by `DialogueBridge` on `day_started`) |
| `trust_central` | int | 0 | −5…+5 |
| `signal_attunement` | int | 0 | 0…10 |
| `tape_clues_found` | int | 0 | 0…7 |
| `math_key_fragments` | int | 0 | 0…4 |
| `albatros_contact` | int | 0 | 0…3 |
| `escape_arranged` | bool | false | |
| `nowak_fate_known` | bool | false | |
| `kept_logbook` | bool | false | |

Rules:
- Only two things modify variables: **Dialogic** (choices in timelines) and devices through `GameEvents` → `GameState.set_flag()`.
- Sync happens only in `DialogueBridge`: GameState → Dialogic after a load and on `day_started`; Dialogic → GameState on `timeline_ended`, followed by `save_game()`.
- To add a variable, update GDD §5 first, then this table, then Dialogic. Never rename an existing variable (it breaks saves). `check_project.py` checks that this table matches GDD §5.

## Naming conventions
- Files and folders: `snake_case` (`radio_tuner.gd`, `day_01.tres`, `tape_player.tscn`).
- Variables, functions, signals: `snake_case`, with a `_` prefix for private members. Constants: `UPPER_SNAKE_CASE`.
- Classes (`class_name`), scene nodes, enums: `PascalCase` (`RadioTuner`, `DayManager`, `State.ACTIVE`).
- Autoloads: `PascalCase` (`GameEvents`, `GameState`).
- Full static typing everywhere (`var x: float`, `-> void`, typed arrays `Array[StringName]`, typed loops). The `untyped_declaration` / `unsafe_*` warnings are on, and the post-edit hook flags untyped code.
- Order within a file: `class_name`, `extends`, `##` docstring, enums, signals, constants, `@export`, public vars, private vars, `_ready`, public methods, private methods, `_on_*` callbacks.

## Structure
```
.claude/agents/    specialist subagents (see docs/AGENT_WORKFLOW.md)
.claude/skills/    workflows: /milestone, /validate, /new-day, /new-interactable, /write-timeline, /session-end,
                   /quest-deploy, /render-check, /xr-pickable, /lighting-pass
.claude/settings.json  hooks + permissions (the harness)
docs/              GAME_DESIGN_DOCUMENT.md (canon), ROADMAP.md (progress), AGENT_WORKFLOW.md (process)
src/autoload/      singletons (GameEvents, GameState)
src/core/          systems with no 3D representation (DayManager, DialogueBridge, utils)
src/interactables/ device components (RadioTuner, TapePlayer, ...)
src/resources/     Resource class definitions (DayConfig, TapeData, TunerConfig)
  days/ tapes/ tuners/   .tres instances (day_01.tres, n01.tres, default_tuner.tres)
src/ui/            UI scripts for Viewport2Din3D
dialogic/          Dialogic timelines (.dtl) and characters (.dch), English
tests/unit/        GUT tests (test_*.gd)
tools/             validate.sh, checks/, hooks/
scenes/main/       main scenes
scenes/prefabs/    prefabs (player, radio, tape deck, console)
assets/audio|models
addons/            third-party plugins. NEVER edit them (hook-enforced)
```

## Don'ts
- Don't edit files in `addons/` (blocked by the `guard_paths.py` hook).
- Don't change the renderer, MSAA or XR settings in `project.godot` unless explicitly asked (checked by `check_project.py`).
- Don't add singletons beyond `GameEvents` and `GameState` (+ `Dialogic`, which the plugin adds).
- Don't claim a task is done without running `tools/validate.sh` and saying which stages ran and which were skipped.
