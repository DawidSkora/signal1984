# Agent workflow: how Signal 1984 is built with coding agents

This repo is set up for **agent-driven game development** with Claude Code. The harness has five parts:

| Layer | Where | Purpose |
|---|---|---|
| **Context** | `CLAUDE.md`, `.cursorrules`, `docs/GAME_DESIGN_DOCUMENT.md`, `docs/ROADMAP.md` | Persistent project memory: rules, canon, progress. Loaded or injected every session. |
| **Specialists** | `.claude/agents/*.md` | Narrow-role subagents with their own context, tools and model tier. |
| **Workflows** | `.claude/skills/*/SKILL.md` | Repeatable procedures: `/milestone`, `/validate`, `/new-day`, `/new-interactable`, `/write-timeline`, `/session-end`; headset and art lessons: `/quest-deploy`, `/render-check`, `/xr-pickable`, `/lighting-pass`. |
| **Guardrails** | `.claude/settings.json` + `tools/hooks/` | Deterministic hooks: rules enforced by code, not by prompt. |
| **Verification** | `tools/validate.sh`, `tools/checks/`, `tests/unit/` | One command answers "is it healthy?": static checks, Godot headless parse, GUT tests. |

## Principles
1. **Spec → contract → parallel build.** The ROADMAP holds the spec. The lead writes the *contract* (signals, Resource fields, node paths, IDs) before spawning agents, so parallel work can't diverge.
2. **One owner per file.** Parallel agents never edit the same file (see the table below). This removes merge conflicts and "last writer wins" bugs.
3. **Deterministic over probabilistic.** Anything checkable by a script is a hook or a check (identity, protected paths, English-only, line limits, typing, canon data, project settings), not a sentence in a prompt.
4. **Verify, don't trust.** Agents' reports are claims. The lead runs `tools/validate.sh` and sends independent reviewers (who see only the diff) before anything counts as done.
5. **Small context per agent.** Briefs point to paths and give the contract; agents return 10–20 line reports. The lead's context stays free for coordination.
6. **Right model for the job.** `opus` for narrative and canon judgement; `sonnet` for implementation and review; `haiku` for mechanical consistency checks.
7. **Canon is code.** The GDD is parsed by `check_project.py` (asset register §8, variables §5), so story and data can't drift silently.
8. **Engine reality check.** Coding agents can't wear a headset. Every milestone ends with a human check on the Quest 2. The ROADMAP marks such items "(needs headset check)".

## Roles and file ownership
| Agent | Model | Writes | Never writes |
|---|---|---|---|
| lead (main session, `/milestone`) | session model | `docs/ROADMAP.md`, plans, small glue fixes | large implementations |
| `narrative-designer` | opus | `docs/GAME_DESIGN_DOCUMENT.md`, `dialogic/**`, `docs/vo/**` | code, scenes, data |
| `gameplay-engineer` | sonnet | `src/**/*.gd`, `src/resources/**/*.tres` | scenes, dialogue, tests |
| `xr-scene-builder` | sonnet | `scenes/**`, `assets/models/**` | gameplay logic |
| `audio-designer` | sonnet | `assets/audio/**`, `docs/AUDIO.md`, audio fields of tape/tuner `.tres` | gameplay logic |
| `test-engineer` | sonnet | `tests/**`, `.gutconfig.json` | production code |
| `gdscript-reviewer` | sonnet | nothing (read-only) | |
| `quest-perf-auditor` | sonnet | nothing (read-only) | |
| `continuity-checker` | haiku | nothing (read-only) | |
| everyone | | | `addons/**`, `.godot/**` (hook-blocked) |

## The session loop (`/milestone`)
```
Orient (ROADMAP status, prerequisites)
  └─ Plan: contract + file ownership + acceptance checks
       └─ Implement: specialists in parallel (one message, multiple agents)
            └─ Verify: tools/validate.sh → gdscript-reviewer ∥ quest-perf-auditor ∥ continuity-checker
                 └─ Fix loop (max 2 rounds, same agent via SendMessage)
                      └─ /session-end: ROADMAP log, commit message, summary
```

## Hooks (always on)
| Event | Script | Effect |
|---|---|---|
| SessionStart | `tools/hooks/session_start.py` | Injects the ROADMAP status + golden rules into context |
| PreToolUse Edit/Write | `tools/hooks/guard_paths.py` | Denies writes to `addons/`, `.godot/`, credentials |
| PreToolUse Bash | `tools/hooks/guard_git.py` | Denies commits/pushes with any identity other than `dawid.skora26@gmail.com` |
| PostToolUse Edit/Write | `tools/hooks/post_edit_check.py` | Feeds back: `.gd` over 200 lines, untyped declarations, missing return types, Polish text in content |

Self-test the hooks: `python3 tools/hooks/selftest.py`. To inspect or disable them, use `/hooks` in Claude Code.

## Verification stages (`tools/validate.sh`)
1. `tools/checks/check_project.py`: line limits, English-only, Quest settings invariants, day data vs GDD §8, variable table vs GDD §5, addon presence (warning).
2. `gdlint` (if `gdtoolkit` is installed).
3. Godot headless import + parse (needs `GODOT` or `godot`/`godot4` on PATH).
4. GUT unit tests in `tests/unit/` (needs `addons/gut`).
Stages that can't run are reported as **skipped**, never as passed.

## On-device check (`tools/deploy_quest.sh`)
With the Quest connected over USB (`adb devices` shows `device`), the lead can export a debug APK, install and launch it, and read the `[GameEvents]` / `[Perf]` lines from `DebugLogger` via logcat. `--log N` only relaunches the game and reads N seconds of log. Interactions (grabbing, turning, pressing) still need a human wearing the headset.

## Tips for the human
- Start a session with: `/milestone` (or "/milestone M1: player rig + radio prefab").
- Do the plugin installation and on-headset checks yourself; agents will ask when they're blocked.
- Keep sessions to one milestone slice. Use `/clear` between milestones; the hooks and docs carry the memory.
- Optional: a Godot MCP server (an editor bridge) can give agents live editor access later. Add it to `.mcp.json` only after you've reviewed the server's code.
