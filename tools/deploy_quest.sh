#!/usr/bin/env bash
# Build a debug APK, install it on the connected Quest and stream the game's log.
#   tools/deploy_quest.sh            export + install + launch + 30 s of log
#   tools/deploy_quest.sh --log 120  only (re)launch and read N seconds of log
# Notes: the godot-openxr-vendors plugin is an AAR plugin, so the preset MUST use
# Gradle build (gradle_build/use_gradle_build=true); the build template in android/
# is (re)installed automatically. Without it the APK silently lacks libopenxr_loader.so.
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT_BIN="${GODOT:-$(command -v godot4 || command -v godot || true)}"
ADB="${ADB:-$HOME/Android/Sdk/platform-tools/adb}"
PKG="com.signal1984.game"
ACTIVITY="$PKG/com.godot.game.GodotAppLauncher"
APK="build/signal1984_quest.apk"
SECONDS_LOG=30

if [[ "${1:-}" == "--log" ]]; then
  SECONDS_LOG="${2:-30}"
else
  [[ -z "$GODOT_BIN" ]] && { echo "Godot binary not found (set GODOT)"; exit 1; }
  grep -q '^gradle_build/use_gradle_build=true' export_presets.cfg \
    || { echo "export_presets.cfg: Gradle build must be enabled for the OpenXR vendors plugin"; exit 1; }
  mkdir -p build
  echo "== export (debug, Gradle)"
  timeout 1500 "$GODOT_BIN" --headless --xr-mode off --path . --install-android-build-template \
    --export-debug "Meta Quest 2" "$APK" >build/export.log 2>&1 || { tail -30 build/export.log; exit 1; }
  listing="$(unzip -l "$APK")"
  [[ "$listing" == *libopenxr_loader.so* ]] || { echo "FAIL: APK lacks libopenxr_loader.so"; exit 1; }
  echo "== install"
  rm -f "$APK.idsig"
  "$ADB" install -r --no-incremental "$APK" | tail -1
fi

"$ADB" get-state >/dev/null 2>&1 || { echo "No headset (adb get-state failed)"; exit 1; }
"$ADB" shell am force-stop "$PKG"
"$ADB" logcat -c
"$ADB" shell am start -n "$ACTIVITY" >/dev/null
echo "== log for ${SECONDS_LOG}s (put the headset on now)"
timeout "$SECONDS_LOG" "$ADB" logcat -s godot:V | grep --line-buffered -E "ERROR|SCRIPT|\[GameEvents\]|\[Perf\]|OpenXR|StartXR"
exit 0
