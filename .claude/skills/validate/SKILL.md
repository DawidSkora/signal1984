---
name: validate
description: Run the Signal 1984 project validation (static checks, Godot headless import/parse, GUT tests) and interpret the results. Use before claiming any task done or when the user asks whether the project is healthy.
---
# /validate

1. Run `tools/validate.sh` (use `--static` only when asked for a quick check).
2. Report per stage: `static checks`, `gdlint` (if installed), `godot import + script parse`, `GUT unit tests`, and whether each one ran, passed, failed or was skipped (with the reason, e.g. "Godot binary not found").
3. For each FAIL, give `file:line` and the likely fix, and name the owning agent (docs/AGENT_WORKFLOW.md ownership table).
4. Treat WARN lines about missing addons as setup steps for the user (SETUP.md §2), not as code bugs.
5. Never summarise skipped stages as passed.
