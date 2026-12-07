#!/usr/bin/env python3
"""PreToolUse (Edit|Write): block writes to protected paths.

addons/ holds third-party plugins (godot-xr-tools, dialogic, openxr-vendors, gut) and is
never edited by agents. .godot/ is the engine cache. Credentials never get written.
"""
import json
import os
import sys

PROTECTED_DIRS = ("addons/", ".godot/", "android/build/")
PROTECTED_FILES = ("export_credentials.cfg",)


def main() -> int:
    data = json.load(sys.stdin)
    path = (data.get("tool_input") or {}).get("file_path", "")
    root = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
    rel = os.path.relpath(os.path.abspath(path), root) if path else ""
    reason = ""
    if any(rel.startswith(d) for d in PROTECTED_DIRS):
        reason = f"{rel} is a protected path (third-party plugin or engine cache). " \
                 "Do not edit plugins; write a component in src/ that connects to their signals."
    elif os.path.basename(rel) in PROTECTED_FILES:
        reason = f"{rel} holds credentials and must not be written by agents."
    if reason:
        print(json.dumps({"hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": reason}}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
