---
name: quest-deploy
description: Build, install and run Signal 1984 on the connected Meta Quest 2, optionally with a fresh save, then read FPS and errors from logcat. Use after any change the user must check in the headset, and to measure the 72 FPS budget.
---
# /quest-deploy

## Commands
- Godot binary: `GODOT=$HOME/test/utilities/godot/Godot_v4.7.2-stable_linux.x86_64` (deploy fails with "Godot binary not found" without it).
- adb: `~/Android/Sdk/platform-tools/adb`. Check `adb devices` first; no device → ask the user to plug in and allow USB debugging.
- Fresh save (new game from Day 1): `adb shell am force-stop com.signal1984.game; adb shell run-as com.signal1984.game rm -f files/savegame.save`. Skip it when the user is testing Continue or a later day.
- Deploy: `GODOT=... timeout 900 tools/deploy_quest.sh` (exports, installs, launches). The user allowed this script without asking.
- Never read `export_credentials.cfg` or keystores.

## Reading results
- `adb logcat -d | grep "\[Perf\]"`: `fps`, `frame_ms` (CPU), `draw_calls`, `objects`.
- **FPS is only valid while the headset is worn.** Check `adb shell dumpsys power | grep mWakefulness`; `Asleep` means the samples (e.g. 41–46 fps) are meaningless. Ask the user to put it on for ~30 s, then read again.
- Errors: `adb logcat -d | grep -E " E godot"`. Known harmless: "Viewport Texture must be set to use it" at startup.

## Screenshots from the headset
- `adb shell am startservice -n com.oculus.metacam/.capture.CaptureService -a TAKE_SCREENSHOT`, then `adb pull /sdcard/Oculus/Screenshots`. Clear the folder first.
- Run it in the background: wait until `mWakefulness=Awake`, relaunch the game (`adb shell monkey -p com.signal1984.game -c android.intent.category.LAUNCHER 1`), capture every 4 s and paste the shots into one grid with PIL. The user only has to wear the headset.
- Each capture's toast appears as a black rectangle in the next shot. Ignore it.

## Headset playtest loop
1. Before deploying, run `tools/validate.sh` and a render check (`/render-check`) for visual changes.
2. Tell the user in Polish exactly what to try (numbered, 2–4 checks) and what you changed.
3. Feedback is in player terms ("paper falls through the desk", "hand through the middle"). Turn it into a headless probe or render before guessing; see `/xr-pickable` for grab/physics.
4. Things that work in the editor can fail only in the exported build (see the export-override rule in `/xr-pickable`). Suspect that first when "it works on desktop".
5. Commit validated fixes and push without asking (hobby project), as DawidSkora <dawid.skora26@gmail.com> only.
