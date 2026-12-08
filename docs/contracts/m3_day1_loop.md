# M3 contract — full Day 1 loop

Shared interfaces for the M3 session. Agents implement against this file; any
deviation is reported back to the lead before other files depend on it.
Canon: `docs/GAME_DESIGN_DOCUMENT.md` §4 (loop) and §6 Day 1. Rules: `CLAUDE.md`.

## Day flow (who does what)

```
TitleBoard (New Game / Continue)
  -> GameEvents.new_game_requested / continue_requested
  -> GameFlow: new -> GameState.reset() + save; emits day_start_requested(index)
  -> DayManager.start_day(index)
       emits radio_target_changed, day_started(i), power_changed(powered),
             teletype_message_requested(teletype_message_id), phase_changed(&"intro")
       intro: line_call_requested(intro_timeline_id) (Central on the service line)
              unless transmission:<intro> is already done
  Phases 2-4 in any order: maintenance task, tape (tape:<id>), radio (radio_tuned + transmission:<radio>)
  Report (PTT): DayManager forwards report_requested -> line_call_requested(report_timeline_id)
       ONLY when DayPhaseGate.can_report(day, GameState.completed_interactions) and not done yet
  All required interactions done -> DayManager state COMPLETED, phase_changed(&"sleep")
       (day_completed is NOT emitted here any more)
  Bunk hold -> sleep_requested -> (only in COMPLETED) DayManager state NIGHT, night_started(i)
  NightDirector: fade out, clock_time_changed(3, 0), fade in, emits night_event_ready
  DayManager: night timeline on the radio (radio_transmission_requested(night_timeline_id)),
       on its radio_transmission_ended (or immediately if none/already done) -> night_ended(i)
  NightDirector: fade out, emits morning_ready
  DayManager: day_completed(i) (GameState advances index, clears interactions, saves)
       -> start_day(i + 1) (FINISHED + all_days_completed past the last day)
  NightDirector on day_started: clock_time_changed(7, 0), fade in
```

Phases (`phase_changed` argument, StringName): `&"intro"`, `&"tasks"` (phases 2-4),
`&"report"` (gate open, report not done), `&"sleep"` (all required done), `&"night"`.

## GameEvents — new signals (all with `@warning_ignore("unused_signal")`)

| Signal | Emitted by | Listened by |
|---|---|---|
| `power_changed(powered: bool)` | DayManager (day start; maintenance task done when `starts_unpowered`) | TapePlayer, RoomPowerLights |
| `phase_changed(phase: StringName)` | DayManager | DebugLogger (log only) |
| `teletype_message_requested(message_id: String)` | DayManager (day start) | Teletype |
| `tape_listened(tape: TapeData)` | TapePlayer (at `listened_time_s`, or on finish when 0) | DayManager -> `interaction_completed(tape.get_interaction_id())` |
| `sleep_requested` | Bunk | DayManager |
| `night_started(day_index: int)` | DayManager | NightDirector |
| `night_event_ready` | NightDirector | DayManager |
| `night_ended(day_index: int)` | DayManager | NightDirector |
| `morning_ready` | NightDirector | DayManager |
| `clock_time_changed(hour: int, minute: int)` | NightDirector | WallClock |
| `dialogue_signal(argument: String)` | DialogueBridge (forwards Dialogic `signal_event`) | LogbookProp |
| `new_game_requested` / `continue_requested` | TitleMenu (UI) | GameFlow |
| `day_start_requested(day_index: int)` | GameFlow | DayManager |

`tape_playback_finished` stays (end of the stream) but no longer completes `tape:<id>`.

## Resources

- `DayConfig` + `@export var starts_unpowered: bool = false` (Progression group). `day_01.tres`: `true`.
- `TapeData` + `@export var listened_time_s: float = 0.0` (0 = end of stream),
  `@export var clue_id: StringName = &""`, `@export var clue_time_s: float = 0.0`.
  `n01.tres`: `clue_id = &"clue:n01"`, times set by the audio placeholder.
- New `TeletypeMessage` (`src/resources/teletype_message.gd`): `message_id: String`,
  `header: String`, `text: String` (multi-line). Instances: `src/resources/teletype/<message_id>.tres`
  (`teletype_day01.tres`).

## Story variables from devices (GameState)

- `interaction_completed(&"clue:<id>")` -> `tape_clues_found += 1`; `&"key:<id>"` -> `math_key_fragments += 1`.
  Once per ID (completed list dedupes), then `save_game()`. `clue:logbook` is NOT emitted by devices
  (the report timeline sets it in Dialogic).
- DialogueBridge pushes GameState -> Dialogic before EVERY timeline start (so a clue found
  mid-day is not overwritten by the pull at timeline end).

## Components (exports are the scene contract)

| Class (file) | Exports | Behaviour |
|---|---|---|
| `DayPhaseGate` (`src/core/day_phase_gate.gd`, RefCounted, static) | — | `can_report(day: DayConfig, done: Array[StringName]) -> bool`: maintenance task (if any), `tape:<tape_id>` (if any) and `transmission:<radio_timeline_id>` (if any) all in `done`. `phase_for(day, done, state_completed: bool) -> StringName`. |
| `GameFlow` (`src/core/game_flow.gd`, Node in Systems) | — | Handles new/continue once per session (guard), see flow. |
| `NightDirector` (`src/core/night_director.gd`, Node in Systems) | `fade_time_s: float = 1.5`, `night_hour: int = 3`, `morning_hour: int = 7` | Uses `XRToolsFade.set_fade(self, Color)` resolved at runtime (duck-typed via the class name lookup / `has_method`), tweens, no `_process`. Without xr-tools it just emits the signals after short timers. |
| `FuseBox` (`src/interactables/fuse_box.gd`) | `slots: Array[Node3D]` (xr-tools snap zones), `slot_ratings: Array[StringName]`, `task_id: StringName = &"fuses_replaced"` | Re-evaluates on every slot `has_picked_up`/`has_dropped`: all slots hold a fuse whose meta `fuse_rating == slot_ratings[i]` and meta `fuse_blown == false` -> `interaction_completed(task_id)` once. Fuse pickables: group `fuse`, meta `fuse_rating` (StringName), `fuse_blown` (bool). Public `evaluate() -> bool` for tests. |
| `Teletype` (`src/interactables/teletype.gd`) | `printout: Node3D`, `printout_label: Label3D`, `print_player: AudioStreamPlayer3D`, `messages_dir: String = "res://src/resources/teletype"` | On `teletype_message_requested(id)`: loads `<dir>/<id>.tres`, sets label text (`header` + blank line + `text`), resets the printout to its feed transform, plays the print sound. Picking the printout up -> `interaction_completed(&"printout_taken")` (optional, not required). Public `show_message(msg: TeletypeMessage)`. |
| `Bunk` (`src/interactables/bunk.gd`) | `button: Node3D` (area button), `hold_time_s: float = 1.5` | Held for `hold_time_s` (one-shot Timer, cancelled on `button_released`) -> `sleep_requested`. Public `hold_completed()` for tests. |
| `WallClock` (`src/interactables/wall_clock.gd`) | `hour_hand: Node3D`, `minute_hand: Node3D` | Rotates hands (local Z) on `clock_time_changed`. |
| `RoomPowerLights` (`src/interactables/room_power_lights.gd`) | `lights: Array[Light3D]`, `powered_energy: float = 1.0`, `unpowered_energy: float = 0.25` | Sets energy on `power_changed`. |
| `LogbookProp` (`src/interactables/logbook_prop.gd`) | `prop: Node3D` | On `dialogue_signal("logbook_sent")`: `GameState.set_flag("logbook_sent", true)` + hide. On `day_started`: visible = not flag. |
| `TitleBoard` (`src/ui/title_board.gd`, on the 3D board root) | `screen: Node3D` (Viewport2Din3D) | Hides itself and disables the screen collision on `day_started`. |
| `TitleMenu` (`src/ui/title_menu.gd`, Control in the board viewport) | `new_game_button: Button`, `continue_button: Button` | Continue disabled when `not GameState.has_save()`. Buttons emit `new_game_requested` / `continue_requested` (debounce: ignore presses within 300 ms, see `TerminalChoiceButton`). |
| `TapePlayer` (existing) | + nothing new | Play refused while unpowered (`power_changed(false)`); default powered. One-shot Timers from the current position: `listened_time_s` -> `tape_listened`, `clue_time_s` -> `interaction_completed(clue_id)`; cancelled on stop/eject. |

Main scene: `DayManager.start_on_ready = false` (the title board starts the game).

## Timelines and assets (paths are fixed)

- `dialogic/characters/dispatcher.dch` — Central Dispatcher, display name "Dispatcher 4".
- `dialogic/timelines/day01_intro.dtl` (Central, service line), `day01_report.dtl`
  (Central; the logbook choice: send -> `trust_central += 1` + `[signal arg="logbook_sent"]`;
  no logbook -> `kept_logbook = true`, `tape_clues_found += 1`), `day01_night.dtl`
  (radio switches on: plays `res://assets/audio/placeholder/sfx_night_static_laugh.wav`, minimal text).
- `src/resources/teletype/teletype_day01.tres` — morning printout (GDD §6 Day 1).
- Audio placeholders (`assets/audio/placeholder/`): `tape_n01_placeholder.wav` (content, then ~20 s
  silence, then a short "voice" blip = the clue), `sfx_night_static_laugh.wav` (~4 s),
  `sfx_teletype_print.wav` (~2 s), `sfx_power_on.wav` (~1 s).
