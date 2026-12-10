# ROADMAP — production plan for "Signal 1984"

> **For the coding agent:** at the start of every session, read the *Status* section, pick the first milestone that is not closed and work only within its scope. When a task is done, tick it `[x]` and add an entry to the *Session log*. Story canon: `docs/GAME_DESIGN_DOCUMENT.md`. Process: `docs/AGENT_WORKFLOW.md`; run sessions with `/milestone`, close them with `/session-end`.

## Status

| Milestone | State |
|---|---|
| M0 — Foundations (structure, `project.godot`, EventBus, GameState, DayManager, RadioTuner, TapePlayer) | ✅ done |
| M0.5 — Story documentation (GDD, ROADMAP, `day_01.tres`, `day_02.tres`) | ✅ done |
| M0.6 — English-first switch + agent harness (agents, skills, hooks, validate.sh, GUT tests) | ✅ done |
| M1 — Greybox + VR player + radio + tape recorder | ✅ done |
| M2 — Dialogic + 3D terminal + audio filters | ✅ done |
| M3 — Full Day 1 loop | ✅ done |
| M4 — Days 2–7 + 4 endings | ☐ |
| M5 — Art, lighting, ambience, 72 FPS optimization | 🔶 vertical-slice visuals pulled forward (before M4) |

Rule shared by all milestones: **each one ends with a build running on Quest 2** (or at least in the editor with the XR Simulator when no headset is available) and an FPS check.

---

## M1 — Grey room + VR player + radio dial + tape player
**Goal:** the player stands in a 1:1 grey room, grabs objects, turns the radio dial and hears the static change, inserts a tape and plays it.

**Manual setup required (SETUP.md §2):** `godot-xr-tools`, `godot-openxr-vendors` and `gut` installed and enabled; a Godot binary on PATH or in `GODOT` so agents can run `tools/validate.sh` in full.

Tasks:
- [x] `scenes/prefabs/player.tscn` — player built from xr-tools (hands, pickup, direct movement + snap turn, PlayerBody). No custom code.
- [x] `scenes/main/main.tscn` — `StartXR` (72 Hz), player, room greybox in CSG → once the dimensions are approved, convert to `MeshInstance3D` + `StaticBody3D` (no CSG in the build). *(Built directly from `StaticBody3D` boxes, so no CSG conversion is needed.)*
  - Room layout per GDD §2.1: console, tape recorder, teletype (dummy), radar (dummy), fuse box (dummy), bunk, window, door to the gangway.
- [x] `scenes/prefabs/radio_r108.tscn` — `XRToolsInteractableHinge` + `RadioTuner` + `default_tuner.tres`; dial pointer (simple mesh rotation/offset driven by the `frequency_changed` signal).
- [x] `src/interactables/frequency_dial_display.gd` — component that moves the dial pointer (≤50 lines).
- [x] `scenes/prefabs/tape_deck.tscn` — `XRToolsSnapZone` + 2× `XRToolsInteractableAreaButton` + `TapePlayer`.
- [x] `scenes/prefabs/tape_reel.tscn` — pickable cassette/reel with `tape_data` metadata.
- [x] `src/resources/tapes/n01.tres` — `TapeData` with placeholder audio (`assets/audio/placeholder/`).
- [x] Placeholder audio: looping static, tuning tick, 30 s test recording.

**Acceptance criteria:**
- [x] Stable 72 FPS on Quest 2 (Meta OVR Metrics / `Performance.TIME_FPS` in the log). *(verified 2026-12-08: `[Perf] fps=72 frame_ms=1.4 draw_calls=15`)*
- [x] Turning the dial changes the frequency across 88–108 MHz, the static fades at 96.2 MHz (target from `day_01.tres`), `frequency_locked` appears in the log. *(verified on Quest 2026-12-08)*
- [x] Tape inserted into the snap zone → Play plays it through the `Tape` bus with band-pass; Stop stops it; removing it = eject. *(verified on Quest 2026-12-08: `tape_inserted` / `tape_playback_started` / `tape_playback_stopped` / `tape_ejected`)*
- [x] No new script > 200 lines; zero code copied from xr-tools.

**Out of scope:** Dialogic, UI, saving, final art.

---

## M2 — Dialogic 2 + 3D terminal + radio filters
**Goal:** radio transmissions and reports are Dialogic timelines, displayed as text on a 3D terminal/teletype screen, with the voice filtered as if coming from a speaker.

**Manual setup required:** Dialogic 2 installed and enabled (SETUP.md §2.3), variables from `CLAUDE.md` created in Dialogic.

Tasks:
- [x] `scenes/prefabs/terminal_screen.tscn` — `Viewport2Din3D` (xr-tools) with a subviewport containing the Dialogic layout (style: green phosphor, monospace). Choices are selected with the `function_pointer` on the right hand.
- [x] `src/ui/terminal_style.gd` — adapt the Dialogic layout for 3D (font size, contrast, no expensive animations).
- [x] Variable sync `DialogueBridge` ↔ `GameState.flags` (list in `CLAUDE.md`): GameState → Dialogic after loading and on `day_started`; Dialogic → GameState on `timeline_ended` + `save_game()`.
- [x] Dialogic voices routed to the `Radio` bus (band-pass) or `Line` bus (service line, separate filter) — buses created by `AudioBusUtil`.
- [x] `src/interactables/ptt_microphone.gd` — service line transmit button → `GameEvents` (report request). Does not call Dialogic directly.
- [x] Test timeline `day01_radio` (3 lines from Brekke, placeholder text).

**Acceptance criteria:**
- [x] Tuning to 96.2 MHz starts `day01_radio`, the text appears on the terminal, and it ends with `transmission:day01_radio`.
- [x] A dialogue choice changes a variable in Dialogic and is written to `user://savegame.save`. *(verified on Quest: `albatros_contact = 1` in the save after one choice)*
- [x] No FPS drops with an active Viewport2Din3D (update mode: `When Visible`/`Once` after a text change). *(verified on Quest 2026-12-08: fps 71–72 during transmissions; screen redraws only while a timeline runs)*

---

## M3 — Full Day 1 loop
**Goal:** Day 1 playable from waking up to sleeping and saving, according to GDD §4 and §6 (Day 1).

Tasks:
- [x] Extend `DayManager` with the loop phases (intro → maintenance → tape → radio → report → night) and report gating (available only after phases 2–4). If the file exceeds 200 lines — split out `day_phase_gate.gd`.
- [x] `src/interactables/fuse_box.gd` + prefab — 3 slots (snap zones) for fuses with ratings; full set → `interaction_completed(&"fuses_replaced")` + console power (`power_restored` signal in GameEvents).
- [x] `src/interactables/teletype.gd` + prefab — "prints" the day's printout (`teletype_message_id`); the printout is pickable (`Label3D` on a quad).
- [x] `src/interactables/bunk.gd` — lying down in the bunk (zone + button hold) → night → `advance_to_next_day()`.
- [x] Night event at 03:00: wall clock, the radio switches itself on (`night_timeline_id`).
- [x] Day 1 hidden clues: `clue:n01` (silence at the end of the tape), `clue:logbook` (choice in the report).
- [x] Day 1 timelines: `day01_intro`, `day01_radio`, `day01_report`, `day01_night` (full text per the GDD).
- [x] Title/continue screen as a board in the room (Viewport2Din3D): New Game / Continue.

**Acceptance criteria:**
- [x] Day 1 completed in 20–40 min with no blocking bugs. *(Full playthrough on Quest 2026-12-10.)*
- [x] Quitting mid-day and coming back → state preserved (completed interactions, variables).
- [x] After the night, Day 2 starts (even if empty).

**Next:** M4, starting with Day 2 content (`day02_*` timelines, `teletype_day02.tres`). Before adding more to `src/interactables/teletype.gd` (182 lines), split the holder/return logic into a `printout_holder.gd` component.

Lessons: overrides of children of an instanced scene placed in another scene (`[node name="X" parent="Instance" index="0"]` without `type`) are lost in the Quest export; give such objects their own inherited prefab (as `fuse.tscn`, `printout.tscn`) and override only root properties per instance. On GodotPhysics, thin box colliders (paper, tape) sink up to 1 cm (allowed penetration) and jitter: use a few small sphere contacts. xr-tools hand grab points use the aim convention (palm at ±0.02, −0.05, +0.10 from the point).

---

## M4 — Days 2–7 + the 4-ending system
**Goal:** the whole story playable, all data assets and dialogue in place.

Tasks:
- [ ] `src/resources/days/day_03.tres` … `day_07.tres` per GDD §8.
- [ ] `src/resources/tapes/n01…n06.tres`, `m07.tres`.
- [ ] Tape mechanics: 4.75 cm/s speed (pitch_scale 0.5) and reverse playback (a separate, reversed `AudioStream` in `TapeData`) — needed for the clues.
- [ ] Devices for days 2–7 (each as a small component + prefab): oscilloscope (2 dials + pulse counter), radar (azimuth slider, tube), teletype with punched tape reader, generator + lighthouse clutch, hydrophone channel switch, transmitter desk (key-locked grille, power fuses, feeder), Morse key, door to the gangway.
- [ ] Optional: a `RadioChannel` resource (extra frequencies for a day, e.g. the Echo cutting into the conversation with Brekke on Day 4) — only if the GDD requires it.
- [ ] `src/core/ending_resolver.gd` — pure functions: which endings are unlocked based on `GameState.flags` (conditions from GDD §7). Forces *Call of the Deep* at `signal_attunement >= 10`.
- [ ] Timelines for all days + `ending_cog`, `ending_deep`, `ending_sabotage`, `ending_breakthrough`.
- [ ] Per-day room changes (weather outside the window, notes on the board, the lifeboat) — via `DayConfig`, not code.

**Acceptance criteria:**
- [ ] Each of the 4 endings reachable in testing (debug variable setup + playing through Day 7).
- [ ] The variable balance table (GDD §5.1) matches the timelines.

---

## M5 — Presentation and Quest 2 optimization
**Goal:** the game looks and sounds like a finished product, stable 72 FPS.

**Vertical slice (2026-12-10, pulled forward at the user's request; contract `docs/contracts/m5_visual_slice.md`):**
- [x] Materials `assets/materials/mat_*` (tinted triplanar albedo from Quaternius CC0 `T_Trim_03`, 1024² VRAM), LED emission materials.
- [x] WorldEnvironment: `#050a12` background, depth fog, glow (to be confirmed at 72 FPS on the headset), cold low ambient.
- [x] Lights without shadows: Moonlight `#3a6ea5` (static bake), DeskLamp `#ff9d3b` range 2.5 (dynamic, dimmed by RoomPowerLights), lighthouse spot (realtime).
- [ ] `LightmapGI` set up; **bake in the editor** (Room/LightmapGI → Bake Lightmaps) and commit the `.lmbake`.
- [x] Window opening in the east wall, ocean plane (`ocean_waves.gdshader`), lighthouse beam sweeping every ~11 s (`LighthouseBeam.set_active` for GDD Day 5).
- [x] Radio power/signal LEDs (`ConsoleLedController`), ambient soundscape (wind/waves through a low-pass "window" bus, 50 Hz hum and relay tick only with power), mechanical knob click.
- [x] Headset check: mood ok. Follow-ups done: very dark unpowered room + power-switched ceiling light, document tray removed.
- [ ] Headset re-check: darkness level, black block, power change. 72 FPS while worn confirmed (GPU ~93%).
- [x] Art-direction pass (user brief): warm pendant-lamp island vs cold dark room, no directional fill, ship-steel/wet-concrete/bakelite/olive-steel materials, dirty glass, black storm sea, living devices (needle jitter, irregular status lamps, CRT phosphor flicker), wind gusts behind a 420 Hz low-pass, hum close to the console. Quest: 72 FPS, GPU ~92%.
- [ ] Per-day weather outside the window (GDD pillar 4: Day 5 storm with rain and flickering light, Day 6 fog): data-driven, in M4/M5.
- [ ] GPU headroom (91-93% at 72 FPS): bake LightmapGI; consider UV mapping instead of world triplanar on small devices; keep at most 3 dynamic lights in view (perf audit 2026-12-10).
- [ ] Debanding (light falloff rings on walls) needs a `project.godot` setting: ask the user first.

Tasks:
- [ ] Low-poly models (`assets/models/`): budget ≤ 100k triangles for the whole room, shared materials, texture atlas ≤ 2048² ASTC.
- [ ] Lighting: baked `LightmapGI`, all lights `Static`, no dynamic shadows; only lamp/indicator emission is dynamic, via materials.
- [ ] Ambience: wind, waves, creaking structure, valve hum, rain (day 5) — `AudioStreamPlayer3D` with a limited number of simultaneous voices.
- [ ] Final voice-actor recordings to replace the placeholders, filter mastering.
- [ ] Profiling: OVR Metrics Tool, `Performance` monitor, draw calls < 100, occlusion culling, LOD where needed.
- [ ] Foveation; if FPS < 72, consider lowering `render_target_size_multiplier`.
- [ ] Release build (production keystore), full playthrough test on the device.

**Acceptance criteria:**
- [ ] 72 FPS for 95% of a full playthrough on Quest 2, no hitches when loading a day.
- [ ] APK size < 1 GB.

---

## Session log
| Date | Milestone | What was done |
|---|---|---|
| 2026-12-07 | M0 | Project structure, `project.godot` (Mobile, OpenXR, MSAA 2x), `export_presets.cfg`, EventBus, GameState, DayManager, DialogueBridge, RadioTuner, TapePlayer, DayConfig/TapeData/TunerConfig resources |
| 2026-12-07 | M0.5 | GDD, ROADMAP, project memory rules, story variables, `day_01.tres`, `day_02.tres`; `.tres` instances moved from `data/` to `src/resources/<kind>/` |
| 2026-12-07 | M0.6 | All story/docs/data translated to English (English-first release). Agent harness: 8 specialist agents, 6 skills, 4 hooks (session context, protected paths, git identity, post-edit checks), `tools/validate.sh` + `check_project.py` (canon/variables/settings/English/line limits), first GUT tests; validate: static ✓, godot skipped (no binary), GUT skipped (not installed) |
| 2026-12-08 | M1 | Player rig (xr-tools + poke), greybox room 4×5×2.6 m, radio R-108 prefab (hinge knob, dial pointer), tape deck + reel (snap zone, area buttons), n01 tape, placeholder audio (looping static via `smpl`), FrequencyDialDisplay, DebugLogger, 28 new tests; review fixes (knob/buttons buried, dial start desync, player reach, static light); export switched to Gradle build (vendors AAR plugin needs it); added `tools/deploy_quest.sh`. validate: static ✓, godot ✓, GUT 37/37 ✓; on Quest: OpenXR ✓, 72 Hz ✓, fps=72 ✓ |
| 2026-12-08 | M1 | Headset fixes: black screen was the player spawning ~6 m off the floor (Stage reference space) → `XRRecenter` player component (recenter on first focus + system recenter); finger pokes moved from wrist (bone 0) to Index_Tip (bone 9) so buttons work; strafe on left stick; continuous CD on the tape reel (fell through the floor); visible tape slot; 88–108 MHz dial scale; `deploy_quest.sh` install fixes. validate: static ✓, godot ✓, GUT 37/37 ✓; both headset acceptance checks passed on Quest → **M1 closed** |
| 2026-12-08 | M2 | Dialogic 2.0-alpha-20 installed. DialogueBridge: timelines by path, terminal style parented into `dialogic_layout_host` (preloaded on day start), Radio/Line voice buses, auto-advance, 9 story variables synced GameState ↔ Dialogic + save on timeline end. `report_requested` / `line_call_requested` signals, PttMicrophone, TerminalScreen (Viewport2Din3D, redraws only during transmissions), green-phosphor TerminalStyle + bundled DejaVu Sans Mono, right-hand pointer, Brekke + `day01_radio`. Headset fixes: timelines already completed in the save are not replayed; one trigger pull pressed a choice twice (double `+= 1`) → debounced TerminalChoiceButton. validate: static ✓, godot ✓, GUT 72/72 ✓; Quest: terminal, choice, save and PTT verified, fps 71–72. Known gap: `day01_report` timeline missing until M3 (PTT ends the call immediately) |
| 2026-12-08 | M3 | Full Day 1 loop: DayManager phases + DayPhaseGate, GameFlow (title board New Game/Continue), NightDirector (fade, 03:00 clock, night radio), FuseBox, Teletype, Bunk, WallClock, RoomPowerLights, logbook/mug/glasses props, Dispatcher + `day01_intro/report/night` timelines, `teletype_day01.tres`, clue:n01 / clue:logbook. Headset playtest fixes: project default Dialogic style (terminal unreadable), fuse labels and blown-fuse visuals driven by metadata (per-instance child overrides do not apply at runtime), spares tray rims + no-bounce fuses, RadioLock (station locks only after 1.5 s dwell), bunk button raised to 0.95 m, TELETYPE nameplate, powered day start tidies the fuse box, printout feeds up on the intro's `teletype_print` cue. Device probe proved the Quest hand grab area never registers a frozen loose pickable → printout held in a snap zone; hand grab points + CCD on the sheet. validate: static ✓, godot ✓, GUT 194/194 ✓; Quest: Day 1 → night → Day 2 and Continue verified, fps 71–72. Open: printout hold/drop retest |
| 2026-12-09 | M3 | Printout fixes from headset retest: own inherited prefab (collision shape was lost in export → not grabbable, fell through surfaces), side grab points + hand-to-hand swap, desk DocumentTray snap zone, return-to-teletype on release elsewhere, MSDF text lifted off the paper. validate: static ✓, godot ✓, GUT 196/196 ✓; not deployed (headset disconnected) |
| 2026-12-10 | M3 | Headset retests: printout palm-aligned grab points, sphere contacts for printout and tape reel, floor-only return, feed slot released after the hand takes the sheet; colliders for radio, tape deck, terminal and PTT microphone. Review: no blocking findings; fixed freed-node guard after await, stale line-call flag on day start, named callbacks, held fuses kept on tidy-up. Perf audit: within budget. validate: static ✓, godot ✓, GUT 197/197 ✓; Quest: full Day 1 playthrough → night → Day 2, Continue verified, fps 71–72 → **M3 closed** |
| 2026-12-10 | M5 (slice) | Art direction slice by 4 specialist agents: textures + 10 materials, environment (fog, glow), moon/lamp/lighthouse lights without shadows, LightmapGI (bake pending), window opening, ocean shader, lighthouse beam, radio LEDs, ambient soundscape + placeholders. validate: static ✓, godot ✓, GUT 218/218 ✓; Quest first sample fps 72 |
| 2026-12-10 | M5 (slice) | Headset feedback: power change invisible -> very dark unpowered room (ambient 0.06, window moon spot, lamp 0.15) + CeilingLight on power; glow off (black block through the ceiling); tray removed. New skills /quest-deploy, /render-check, /xr-pickable, /lighting-pass linked to agents. New packs (ships, watercraft, furniture) reviewed: cartoon models, none used. |
| 2026-12-10 | M5 (slice) | Glow-off build broke the Quest image (one flat colour per frame after ~1 s at 72 FPS); bisected with headset screenshots: glow on renders correctly, so glow is back on. Black block in VR still unexplained. |
| 2026-12-10 | M5 (slice) | Art-direction pass: PendantLamp spot island + BulkheadLamp, directional moon removed, retuned materials + mat_device_steel, ocean/fog darker, IrregularBlinker/NeedleJitter/PhosphorFlicker, RoomPowerLights bulbs, wind gusts. validate: static ✓, godot ✓, GUT 224/224 ✓; Quest 72/72 FPS, GPU 91-93%. |
