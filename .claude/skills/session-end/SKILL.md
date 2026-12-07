---
name: session-end
description: Close a Signal 1984 work session - validate, update ROADMAP checkboxes, status and session log, and prepare a commit message. Use at the end of every /milestone run or when the user says they are done for now.
---
# /session-end

1. Run `tools/validate.sh` and note each stage's result (ran, skipped, failed).
2. In `docs/ROADMAP.md`:
   - tick `[x]` only the tasks whose acceptance check you actually verified. Leave things that need the headset unticked and mark them "(needs headset check)".
   - update the *Status* table if a milestone closed.
   - append a *Session log* row: `| YYYY-MM-DD | Mx | what was done; validate: static ✓/✗, godot ✓/✗/skipped, GUT ✓/✗/skipped |`.
3. If the canon changed, confirm that the GDD was updated in the same session.
4. Propose an English commit message (imperative subject of 72 characters or fewer, body with bullet points). Commit only if the user asked. Identity: `dawid.skora26@gmail.com` (hook-enforced).
5. Give the user a short summary in Polish: done / verified / needs manual check / next task.
