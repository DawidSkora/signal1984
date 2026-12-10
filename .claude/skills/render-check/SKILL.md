---
name: render-check
description: Render frames of a Signal 1984 scene on the desktop (Mobile renderer, XR off) from a chosen camera, optionally after emitting GameEvents, to check visuals, lighting or layout without the headset. Also covers headless probe scripts. Use before deploying visual changes or to investigate a bug the user saw in VR.
---
# /render-check

## Frame render
1. Create a temporary `scenes/debug/look.gd` (Node3D) that adds a `Camera3D`, calls `look_at_from_position(from, to)`, sets `current = true`, waits ~0.3 s, then emits what the test needs (`GameEvents.new_game_requested.emit()`, `GameEvents.power_changed.emit(true)`, ...). Use `@export` vars for the variants.
2. Create `scenes/debug/<name>.tscn` with the script on the root and `res://scenes/main/main.tscn` instanced as a child.
3. Render:
   `$GODOT --xr-mode off --rendering-method mobile --resolution 768x432 --write-movie build/frames/<name>.png --quit-after 200 res://scenes/debug/<name>.tscn`
   The frames are `build/frames/<name>00000NNN.png`; read the last one (`...00000199.png`). Render several `--quit-after` values for animations (lighthouse sweep) and paste them into one grid with PIL to save image reads.
4. Compare states side by side (e.g. unpowered vs powered) in one image.
5. **Always delete `scenes/debug/` and `build/frames/` afterwards.** They must not be committed.

Room coordinates: player eye ~ (0, 1.65, 0.3); desk around z = -2.1, y = 0.95; window in the east wall at (2.0, 1.5, 0.2); ceiling at y = 2.6.

## Desktop vs headset
The desktop render is not the headset: glow/post-processing and multiview artefacts show only on the Quest (a "black cube" through the ceiling was seen only in VR). Darkness looks different in the headset; tune it with the user.

## Headless probes
For numbers rather than images: a `-s $CLAUDE_JOB_DIR/tmp/probe.gd` script that `extends SceneTree`, instantiates the scene in `_initialize()`, `await process_frame` before touching nodes, prints and `quit()`s:
`$GODOT --headless --xr-mode off -s $CLAUDE_JOB_DIR/tmp/probe.gd`
Useful: list every `GeometryInstance3D` with its global AABB to find stray meshes; drop a pickable and print its rest height; check shapes in a grab area.
