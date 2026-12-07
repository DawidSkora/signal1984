---
name: new-interactable
description: Scaffold a new room device for Signal 1984 (component script + prefab + EventBus contract + test) following the RadioTuner/TapePlayer pattern. Use when a ROADMAP task adds a device such as the fuse box, teletype, oscilloscope, radar, telegraph key or lighthouse panel.
---
# /new-interactable <device_name>

Pattern reference: `src/interactables/radio_tuner.gd`, `src/interactables/tape_player.gd`.

1. **Contract** (decide first and write it in the plan):
   - Which godot-xr-tools nodes provide the physical interaction (hinge, slider, area button, snap zone, pickable). We don't write physical interaction.
   - The plugin signals consumed (verify their names in `addons/godot-xr-tools/` with grep).
   - The `GameEvents` signals emitted (add them to `game_events.gd` with `@warning_ignore("unused_signal")`), and the interaction ID it completes (GDD §8 task ID).
   - Data: a new Resource class only if the device has tunable content; otherwise use `@export`s.
2. **Component** `src/interactables/<device_name>.gd` (gameplay-engineer):
   - `class_name <DeviceName>`, `extends Node`, `##` docstring explaining the wiring.
   - Plugin nodes are exported as `Node3D`/`Node` and connected via `_connect_if(source, &"signal", callable)`.
   - A public debug/test entry point (e.g. `set_value()`, `press()`).
   - An enum state machine if the device has modes. At most 200 lines, fully typed.
   - On completion: `GameEvents.interaction_completed.emit(&"<task_id>")`.
3. **Prefab** `scenes/prefabs/<device_name>.tscn` (xr-scene-builder): plugin nodes + component + wired exports + audio players.
4. **Test** `tests/unit/test_<device_name>.gd` (test-engineer): drive the public entry point and assert the GameEvents emissions.
5. Run `tools/validate.sh`, then the gdscript-reviewer.
