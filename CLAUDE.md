# GODMODE Repository

Autonomous multi-agent coding workflow for Claude Code.

## Two Slash Commands

- `/godmode-plan` — Run inside Claude Code. Scans codebase, interviews user (scored to 90%+), creates GitHub issues, generates custom agent skill files. Stops after planning.
- `/godmode-impl` — Run inside Claude Code. The current Claude instance becomes the Orchestrator. Creates an Agent Team and spawns Developer/QA/Merge/Engineer as teammates on demand.

## Shell helpers (just open Claude Code for you)
- `godmode plan` → opens Claude Code, you type `/godmode-plan`
- `godmode impl` → opens Claude Code, you type `/godmode-impl`
- `godmode status` → reads .godmode/status/ files from filesystem
- `godmode stop` → kills tmux session (fallback mode only)

## Agent Architecture

The Orchestrator (YOU, the current Claude Code session) spawns teammates:
1. **Developer** — Spawned per issue, codes in isolated worktrees
2. **QA** — Spawned when Developer finishes, tests everything
3. **Merge** — Spawned when QA passes, creates PRs and merges
4. **Engineer** — Spawned periodically, reviews architecture and creates issues

Communication: Agent Teams messaging (primary) + filesystem status/logs/learnings (source of truth).

## Memory

- `status/*.json` — Live state (reset each session)
- `logs/*.log` — Timestamped activity (rotated, preserved)
- `learnings/*.md` — Permanent institutional memory (survives restarts)
