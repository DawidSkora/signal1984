#!/usr/bin/env python3
"""Self-test for the Claude Code hooks in tools/hooks/. Run: python3 tools/hooks/selftest.py

Feeds synthetic hook payloads to each hook and checks allow/deny/block results.
"""
import json
import os
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
HOOKS = ROOT / "tools" / "hooks"
ENV = {**os.environ, "CLAUDE_PROJECT_DIR": str(ROOT)}
FOREIGN = "someone" + "@" + "example.com"


def run(hook: str, payload: dict) -> str:
    res = subprocess.run([sys.executable, str(HOOKS / hook)], input=json.dumps(payload),
                         capture_output=True, text=True, env=ENV, cwd=ROOT)
    return res.stdout.strip()


def bash(cmd: str) -> dict:
    return {"tool_name": "Bash", "tool_input": {"command": cmd}}


def write(rel: str) -> dict:
    return {"tool_name": "Write", "tool_input": {"file_path": str(ROOT / rel)}}


def main() -> int:
    bad_gd = ROOT / "src" / "core" / "zz_selftest_bad.gd"
    bad_gd.write_text("extends Node\nvar x = 1\nfunc f():\n\tpass\n", encoding="utf-8")
    try:
        cases = [
            ("guard_paths.py", write("addons/dialogic/x.gd"), "deny"),
            ("guard_paths.py", write("src/core/day_manager.gd"), ""),
            ("guard_git.py", bash(f"GIT_AUTHOR_EMAIL={FOREIGN} git " + "commit -m x"), "deny"),
            ("guard_git.py", bash("git " + "commit -m x"), "" if _identity_ok() else "deny"),
            ("guard_git.py", bash("ls -la"), ""),
            ("post_edit_check.py", write("src/core/zz_selftest_bad.gd"), "block"),
            ("post_edit_check.py", write("src/core/day_manager.gd"), ""),
        ]
        failed = 0
        for hook, payload, want in cases:
            out = run(hook, payload)
            ok = (want in out) if want else out == ""
            failed += 0 if ok else 1
            label = payload["tool_input"].get("command") or payload["tool_input"]["file_path"]
            print(f"{'PASS' if ok else 'FAIL'}  {hook:20} {label[-60:]}" + ("" if ok else f"  -> {out}"))
    finally:
        bad_gd.unlink(missing_ok=True)
    print(f"hook selftest: {failed} failure(s)")
    return 1 if failed else 0


def _identity_ok() -> bool:
    out = subprocess.run(["git", "config", "user.email"], capture_output=True, text=True, cwd=ROOT)
    return out.stdout.strip() == "dawid.skora26@gmail.com"


if __name__ == "__main__":
    sys.exit(main())
