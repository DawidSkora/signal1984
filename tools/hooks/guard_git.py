#!/usr/bin/env python3
"""PreToolUse (Bash): enforce the repo's only allowed git identity.

Every commit in this repo must be authored and committed by ALLOWED_EMAIL.
Blocks `git commit` with a wrong configured identity or an identity override,
and blocks `git push` when any commit to be pushed carries another email.
"""
import json
import re
import subprocess
import sys

ALLOWED_EMAIL = "dawid.skora26@gmail.com"


def git(*args: str) -> str:
    try:
        return subprocess.run(["git", *args], capture_output=True, text=True, check=False).stdout.strip()
    except OSError:
        return ""


def deny(reason: str) -> int:
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": "deny",
        "permissionDecisionReason": reason}}))
    return 0


def main() -> int:
    data = json.load(sys.stdin)
    cmd = (data.get("tool_input") or {}).get("command", "")
    if not re.search(r"\bgit\b", cmd):
        return 0
    overrides = re.findall(r"(?:GIT_(?:AUTHOR|COMMITTER)_EMAIL=|user\.email[= ]|--author[= ])\S*", cmd)
    if any(ALLOWED_EMAIL not in o for o in overrides):
        return deny(f"Git identity override detected. Commits here must use {ALLOWED_EMAIL} only.")
    if re.search(r"\bgit\b[^|;&]*\b(commit|merge|rebase|cherry-pick|am)\b", cmd):
        email = git("config", "user.email")
        if email != ALLOWED_EMAIL:
            return deny(f"git user.email is '{email}'. Run: git config user.email {ALLOWED_EMAIL}")
    if re.search(r"\bgit\b[^|;&]*\bpush\b", cmd):
        upstream = git("rev-parse", "--abbrev-ref", "--symbolic-full-name", "@{u}")
        rng = f"{upstream}..HEAD" if upstream else "HEAD"
        emails = set(filter(None, git("log", rng, "--format=%ae%n%ce").splitlines()))
        bad = sorted(e for e in emails if e != ALLOWED_EMAIL)
        if bad:
            return deny(f"Refusing to push: commits with foreign identity {bad}. Only {ALLOWED_EMAIL} is allowed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
