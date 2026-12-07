---
name: milestone
description: Run one production session on Signal 1984 - pick the next ROADMAP task(s), plan, dispatch specialist agents in parallel, validate, review, and log progress. Use when the user says "continue", "next task", "work on milestone N" or starts a work session.
---
# /milestone: orchestrated work session

You are the **producer/lead**. You coordinate; specialists implement. Keep your own context small: delegate file-heavy work and keep the conclusions.

## 1. Orient (no agents yet)
- Read `docs/ROADMAP.md` (*Status* + the current milestone) and the CLAUDE.md sections relevant to the task.
- If the user named a task, use it; otherwise take the first unchecked tasks of the current milestone that fit one session (roughly 1–4 tasks).
- Check prerequisites, e.g. needed plugins in `addons/`. If one is missing, stop and point to the SETUP.md step.

## 2. Plan (short, written)
Write a plan in the conversation:
- **Contract first:** new `GameEvents` signals, Resource fields, node paths and exports, interaction IDs. Shared interfaces are decided *before* parallel work, so agents can't diverge.
- **File ownership:** assign every file to exactly one agent (see docs/AGENT_WORKFLOW.md). Two agents never edit the same file in parallel.
- **Acceptance checks:** which ROADMAP criteria, which tests, which validate stages.
For large or ambiguous tasks, ask the built-in `Plan` agent for the plan first.

## 3. Implement (parallel where independent)
Spawn the specialists in ONE message when their files don't overlap, e.g.:
- `gameplay-engineer`: components and resources
- `xr-scene-builder`: scenes and prefabs (after the contract is fixed; it can wire exports by name)
- `audio-designer`: placeholders, bus specs
- `narrative-designer`: timelines and canon
- `test-engineer`: tests from the contract (it doesn't need to see the implementation)
Each brief contains: goal, the contract, owned files, acceptance checks, "run tools/validate.sh", and the report format. Never paste whole files; point to paths.

## 4. Verify
- Run `tools/validate.sh` yourself. Read the output; don't trust agents' claims.
- Spawn `gdscript-reviewer` and `quest-perf-auditor` (and `continuity-checker` if story or data changed) in parallel on the diff.
- Fix loop: send BLOCKING / SHOULD-FIX findings back to the owning agent (SendMessage to the same agent keeps its context). At most 2 rounds; then surface what remains to the user.

## 5. Close
Run `/session-end`: update ROADMAP checkboxes and the session log, and summarise for the user (in Polish): what was done, which validate stages ran or were skipped, and what needs the headset or editor by hand. Don't commit unless the user asked.
