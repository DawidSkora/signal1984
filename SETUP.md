# SETUP: first launch in the Godot editor

Requirements: **Godot 4.3+ (standard build, not .NET)**, JDK 17, the Android SDK, and a Quest 2 in developer mode.
Optional for agents: Python 3, `gdtoolkit` 4 (`pip install "gdtoolkit==4.*"` for `gdlint`/`gdformat`), and a Godot binary on `PATH` or in `GODOT=/path/to/godot` so that `tools/validate.sh` can run its headless stages.

## 1. Open the project
1. Godot → *Import* → select `project.godot` → *Import & Edit*.
2. Until Dialogic is installed, you will see `DialogueBridge: Dialogic autoload not found` warnings. That's expected.

## 2. Plugins (AssetLib tab at the top of the editor)
Install each one into `addons/` (the default path). Untick any demo/sample folders the installer offers.

1. **Godot XR Tools** (`godot-xr-tools`, the Godot 4 version) → *Project → Project Settings → Plugins* → enable **Godot XR Tools**.
2. **Godot OpenXR Vendors** (`godot-openxr-vendors`, matching your Godot version) → restart the editor (*Project → Reload Current Project*).
3. **Dialogic 2** (`dialogic`) → *Plugins* → enable **Dialogic** → restart the editor. The plugin adds the `Dialogic` autoload itself.
   - Dialogic 2 is still tagged *alpha*, so the AssetLib may not list it for newer Godot versions. Install it from GitHub instead: download *Source code (zip)* of the latest release from https://github.com/dialogic-godot/dialogic/releases (e.g. `2.0-alpha-20`), unpack it and copy **only** its `addons/dialogic/` folder into the project's `addons/` (result: `addons/dialogic/plugin.cfg`). Then open the project and enable the plugin.
   - In *Dialogic → Variables*, create the variables from the table in `CLAUDE.md` (section "Story variables").
   - Create timelines using the IDs from `src/resources/days/*.tres` (e.g. `day01_intro`, `day01_radio`, `day01_report`, `day01_night`) and save them in `dialogic/timelines/`. The full list is in `docs/GAME_DESIGN_DOCUMENT.md` §8.
4. **GUT** (Godot Unit Test, the Godot 4 version) → *Plugins* → enable **Gut**. Agents need it to run `tests/unit/`.
5. In *Project Settings → Autoload*, make sure the order is: `GameEvents`, `GameState`, then `Dialogic`.
6. Check: `tools/validate.sh --static` should no longer print `addons: ... not installed`.

## 3. Export to Quest 2
1. *Editor → Manage Export Templates* → *Download and Install*.
2. *Editor → Editor Settings → Export → Android*: set `Java SDK Path` and `Android SDK Path` (Godot generates the debug keystore itself).
3. *Project → Export*: the **Meta Quest 2** preset is already set up (`arm64-v8a`, XR Mode = OpenXR, Meta plugin enabled).
   - **Gradle build is required** (`Use Gradle Build` is ticked in the preset): godot-openxr-vendors is an AAR plugin, and without Gradle the APK silently lacks `libopenxr_loader.so` and the game starts as a flat window. The Android build template (`android/`, git-ignored) is installed by *Project → Install Android Build Template* or automatically by `tools/deploy_quest.sh`.
4. Connect the headset over USB → the Android icon (*Remote Deploy*) in the top-right corner of the editor, or run `tools/deploy_quest.sh` (export + install + launch + log).
5. Linux only: if `adb devices` shows `no permissions`, add a udev rule for vendor `2833` (Oculus/Meta) in `/etc/udev/rules.d/51-android-quest.rules`: `SUBSYSTEM=="usb", ATTR{idVendor}=="2833", MODE="0660", GROUP="plugdev"`.

## 4. Player scene (`scenes/prefabs/player.tscn`)
We don't write our own player. It is assembled from xr-tools parts (paths may differ slightly between plugin versions):
1. New scene with an `XROrigin3D` root named `Player`. Children:
   - `XRCamera3D`
   - `XRController3D` nodes `LeftHand` (tracker `left_hand`) and `RightHand` (tracker `right_hand`)
2. Under each controller, add instances from `addons/godot-xr-tools/`:
   - `hands/scenes/lowpoly/left_hand_low.tscn` / `right_hand_low.tscn`
   - `functions/function_pickup.tscn` (grabbing)
   - `functions/function_pointer.tscn`, right hand only (`Viewport2Din3D` UI)
   - `functions/movement_direct.tscn` (left hand) and `functions/movement_turn.tscn` (right hand; snap turn reduces motion sickness)
3. Under `XROrigin3D`, add `player/player_body.tscn`.
4. Save as `scenes/prefabs/player.tscn`.
In Milestone 1 the `xr-scene-builder` agent does this for you.

## 5. Wiring `scenes/main/main.tscn`
1. Add an instance of `addons/godot-xr-tools/xr/start_xr.tscn` (**StartXR**) → `Target Refresh Rate = 72`.
2. Add an instance of `scenes/prefabs/player.tscn`.
3. Add a floor (`StaticBody3D` + `CollisionShape3D`) so `PlayerBody` has something to stand on.
4. Run on the headset. You should be standing in an empty room with your hands visible.

## 6. Device prefabs (when the time comes)
- **Radio:** an xr-tools knob (`XRToolsInteractableHinge` + `XRToolsInteractableHandle`; use the xr-tools demo example as a model). Next to it, a `Node` with `src/interactables/radio_tuner.gd`. Assign `hinge`, two `AudioStreamPlayer3D` nodes (static, tick) and a `TunerConfig` resource (`src/resources/tuners/*.tres`). **The hinge angle limits must equal `min/max_angle_deg` in the TunerConfig.**
- **Tape deck:** an `XRToolsSnapZone` for the tape, two `XRToolsInteractableAreaButton` nodes (Play/Stop) and an `AudioStreamPlayer3D`. Add a node with `src/interactables/tape_player.gd` and assign its exports. Every tape (pickable) gets *metadata* `tape_data` of type `TapeData` in the Inspector.
- The `Radio` and `Tape` audio buses with their band-pass filters are created automatically at runtime.

## 7. Working with the agents
Open the project in Claude Code from the repo root. The `.claude/` harness loads automatically: hooks, agents and skills. Start a work session with `/milestone`; see `docs/AGENT_WORKFLOW.md`.
