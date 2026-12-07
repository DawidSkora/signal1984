#!/usr/bin/env python3
"""PostToolUse (Edit|Write): fast feedback on the file that was just written.

- .gd under src/ or tests/: <= 200 lines, static typing on vars/consts/funcs.
- Content files (docs, src, scenes, .claude, tests): English only (no Polish diacritics).
Violations are returned to the agent as a blocking reason so it fixes them immediately.
"""
import json
import os
import re
import sys

MAX_GD_LINES = 200
POLISH = re.compile(r"[\u0105\u0107\u0119\u0142\u0144\u00f3\u015b\u017a\u017c\u0104\u0106\u0118\u0141\u0143\u00d3\u015a\u0179\u017b]")
ENGLISH_SCOPES = ("docs/", "src/", "scenes/", "tests/", ".claude/", "tools/")
ENGLISH_ROOT_FILES = ("CLAUDE.md", "SETUP.md", ".cursorrules", "README.md")
UNTYPED_VAR = re.compile(r"^\s*(?:@\w+(?:\(.*?\))?\s+)*(?:static\s+)?(?:var|const)\s+\w+\s*=(?!=)")
FUNC = re.compile(r"^\s*(?:static\s+)?func\s+\w+\s*\(")


def gd_problems(lines: list[str]) -> list[str]:
    out: list[str] = []
    if len(lines) > MAX_GD_LINES:
        out.append(f"{len(lines)} lines > {MAX_GD_LINES}: split into smaller components.")
    for i, line in enumerate(lines, 1):
        if UNTYPED_VAR.match(line):
            out.append(f"line {i}: untyped declaration (use `: Type` or `:=`).")
        if FUNC.match(line):
            sig = line
            j = i
            while ":" not in sig.split(")")[-1] and j < len(lines):
                sig += lines[j]
                j += 1
            if "->" not in sig:
                out.append(f"line {i}: function without return type (`-> Type`).")
    return out


def main() -> int:
    data = json.load(sys.stdin)
    inp = data.get("tool_input") or {}
    path = inp.get("file_path") or (data.get("tool_response") or {}).get("filePath", "")
    if not path or not os.path.isfile(path):
        return 0
    root = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
    rel = os.path.relpath(os.path.abspath(path), root)
    if rel.startswith(".."):
        return 0
    try:
        with open(path, encoding="utf-8") as f:
            text = f.read()
    except (UnicodeDecodeError, OSError):
        return 0
    problems: list[str] = []
    if rel.endswith(".gd") and rel.startswith(("src/", "tests/")):
        problems += gd_problems(text.splitlines())
    if rel.startswith(ENGLISH_SCOPES) or rel in ENGLISH_ROOT_FILES:
        for i, line in enumerate(text.splitlines(), 1):
            if POLISH.search(line):
                problems.append(f"line {i}: Polish characters; the game and repo are English-first.")
                break
    if problems:
        print(json.dumps({"decision": "block",
                          "reason": f"{rel}: " + " | ".join(problems[:8])}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
