#!/usr/bin/env python3
"""SessionStart: inject project memory (roadmap status + golden rules) into context."""
import os
import re

root = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
roadmap = os.path.join(root, "docs", "ROADMAP.md")
status = ""
if os.path.isfile(roadmap):
    with open(roadmap, encoding="utf-8") as f:
        m = re.search(r"^## Status\n(.*?)(?=^---|^## )", f.read(), re.S | re.M)
        status = m.group(1).strip() if m else ""
print("SIGNAL 1984 - session context (auto-injected by tools/hooks/session_start.py)")
print("Current production status from docs/ROADMAP.md:")
print(status or "(ROADMAP status section not found)")
print("Rules: English-first content | story canon = docs/GAME_DESIGN_DOCUMENT.md | "
      "workflow = docs/AGENT_WORKFLOW.md (/milestone skill) | run tools/validate.sh before "
      "claiming done | commits only as dawid.skora26@gmail.com.")
