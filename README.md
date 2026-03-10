# GODMODE — Autonomous AI Coding Workflow

**Two slash commands. Full autonomy. From idea to deployed code.**

GODMODE turns Claude Code into a multi-agent development team. Two phases:

- **`/godmode-plan`** — Inside Claude Code: scans your codebase, interviews you until 90%+ context, creates GitHub issues, writes custom agent skill files. Then stops.
- **`/godmode-impl`** — Inside Claude Code: YOU become the Orchestrator. Claude reads the skill files, creates an Agent Team, and spawns Developer/QA/Merge/Engineer teammates on demand to build your project.

## How It Works

```
┌─────────────────────────────────┐
│  Terminal                       │
│  $ cd my-project                │
│  $ claude --dangerously-skip-permissions   │
│                                 │
│  Claude Code REPL:              │
│  > /godmode-plan                │
│    ↓ scans, interviews, scores  │
│    ↓ creates GitHub issues      │
│    ↓ writes agent skill files   │
│    ↓ STOPS — you review         │
│                                 │
│  > /godmode-impl                │
│    ↓ YOU become Orchestrator    │
│    ↓ creates Agent Team         │
│    ↓ spawns Developer (coding)  │
│    ↓ spawns QA (testing)        │
│    ↓ spawns Merge (shipping)    │
│    ↓ spawns Engineer (review)   │
│    ↓ manages full pipeline      │
└─────────────────────────────────┘
```

## Step-by-Step: Using GODMODE In Your Workflow

### One-Time Setup (5 minutes)

```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USERNAME/godmode.git ~/godmode

# 2. Install slash commands and shell helpers
cd ~/godmode
chmod +x scripts/*.sh
./scripts/install.sh
source ~/.zshrc

# 3. Verify dependencies
# You need: claude (Claude Code CLI), gh (authenticated), git, jq
# Optional for fallback mode: tmux
```

The installer copies `/godmode-plan` and `/godmode-impl` into `~/.claude/commands/`
so they're available as slash commands in any Claude Code session.

### Every Project: Plan Phase

```bash
# 1. Navigate to your project (new empty dir or existing codebase)
cd ~/my-new-app      # empty dir = new project
# OR
cd ~/existing-app    # has code = existing project

# 2. Open Claude Code
claude --dangerously-skip-permissions

# 3. Run the planning command (this is a slash command INSIDE Claude Code)
> /godmode-plan
```

Claude will:
- Scan the directory (detects new vs existing)
- Interview you in rounds with a 10-dimension scoring system
- Show a context score after each round (target: 90/100)
- Create a GitHub repo (new projects) or use existing
- Create labeled GitHub issues with acceptance criteria
- Write an EPIC PRD to `docs/PRD.md` (if 4+ features)
- Generate 5 custom agent skill files in `.godmode/skills/`
- Initialize learnings files in `.godmode/learnings/`
- Commit everything and **STOP**

**You now review the plan.** Check the issues, read the skill files,
adjust anything before proceeding.

### Every Project: Impl Phase

```bash
# Still in your project directory, open Claude Code again
claude --dangerously-skip-permissions

# Run the implementation command
> /godmode-impl

# Or scope to specific issues:
> /godmode-impl 5,6,7
```

Claude becomes the Orchestrator and:
- Reads the orchestrator skill file (becomes the brain)
- Creates a Claude Code Agent Team
- Spawns a **Developer** teammate for the first issue
- When Developer finishes → Spawns **QA** to test
- When QA passes → Spawns **Merge** to ship
- When QA fails → Messages Developer with failures, respawns
- Every ~3 issues → Spawns **Engineer** for architecture review
- Continues until all issues are done
- Generates completion report and shuts down the team

### Shell Helpers (Optional Convenience)

The shell wrapper just opens Claude Code for you. The real work
happens via slash commands inside:

```bash
godmode plan          # Opens Claude Code → you type /godmode-plan
godmode impl          # Opens Claude Code → you type /godmode-impl
godmode status        # Shows agent status from .godmode/status/ files
godmode stop          # Shows how to stop agents
```

## The Five Agents

| Agent | When Spawned | What It Does |
|-------|-------------|--------------|
| **Orchestrator** | You ARE it (via `/godmode-impl`) | Coordinates everything. Spawns/messages/shuts down agents. Updates skills and learnings. |
| **Developer** | When an issue is ready | Codes in isolated worktree. Conventional commits. Writes learnings when done. |
| **QA** | When Developer finishes | Tests everything. Validates acceptance criteria. Reports pass/fail with details. |
| **Merge** | When QA passes | Creates PR, squash-merges, cleans up branches/worktrees, closes issues. |
| **Engineer** | Every ~3 issues (or on demand) | Reviews architecture, security, performance. Creates new issues for findings. |

The Orchestrator spawns agents **on demand** — not all at once. QA doesn't
exist until there's something to test. Merge doesn't exist until QA passes.

## Communication & Memory

### Three layers per agent:

| Layer | File | Lifespan | Purpose |
|-------|------|----------|---------|
| **Status** | `.godmode/status/{agent}.json` | Reset each session | Live state: working, blocked, done |
| **Logs** | `.godmode/logs/{agent}.log` | Rotated (old preserved) | Timestamped activity trail |
| **Learnings** | `.godmode/learnings/{agent}.md` | **Permanent** | Institutional memory across sessions |

### Agent Teams messaging:
The Orchestrator uses `sendMessage` for real-time coordination:
- Direct messages to specific agents
- Broadcasts to all teammates
- Shutdown requests when work is done

### Filesystem (source of truth):
Status files are always written. This is the persistent record that
survives agent restarts and lets you inspect state from outside Claude Code.

### Learnings persist forever:
```markdown
# .godmode/learnings/developer.md

### Issue #5 — User Auth (2026-03-09)
- Supabase Auth requires callback URL in dashboard before OAuth works
- Use createServerClient from @supabase/ssr, not the browser client
- Session token must be httpOnly cookie, not localStorage
```

Next time any Developer agent spawns, it reads this file first.

## Project Structure

```
godmode/
├── commands/
│   ├── godmode-plan.md      # /godmode-plan slash command
│   └── godmode-impl.md      # /godmode-impl slash command
├── prompts/
│   ├── context-interview.md # Interview scoring system
│   └── skill-generator.md   # Rules for writing agent skills
├── scripts/
│   ├── godmode.sh           # Shell launcher (convenience only)
│   └── install.sh           # Installation
├── skills/                  # Template skills (customized per project)
│   ├── orchestrator/SKILL.md
│   ├── developer/SKILL.md
│   ├── qa/SKILL.md
│   ├── merge/SKILL.md
│   └── engineer/SKILL.md
├── templates/
│   ├── epic-prd.md
│   ├── github-issue.md
│   └── godmode-config.json
├── CLAUDE.md
├── README.md
└── LICENSE
```

## Per-Project Generated Files

After running `/godmode-plan`, your project will contain:

```
your-project/
├── .godmode/
│   ├── config.json              # Project settings
│   ├── skills/                  # Custom agent skills for THIS project
│   │   ├── orchestrator/SKILL.md
│   │   ├── developer/SKILL.md
│   │   ├── qa/SKILL.md
│   │   ├── merge/SKILL.md
│   │   └── engineer/SKILL.md
│   ├── learnings/               # Persistent agent memory
│   │   ├── orchestrator.md
│   │   ├── developer.md
│   │   ├── qa.md
│   │   ├── merge.md
│   │   └── engineer.md
│   ├── status/                  # Live agent state
│   ├── logs/                    # Agent activity logs
│   └── reports/                 # Completion reports
└── docs/
    └── PRD.md                   # EPIC PRD (if applicable)
```

## Philosophy

1. **Plan and Impl are separate.** Review before agents touch code.
2. **Orchestrator spawns agents on demand.** Not all at once — sequentially as the pipeline needs them.
3. **Learnings are permanent.** Agents build institutional knowledge that survives restarts.
4. **Skills are custom per project.** No generic instructions — everything references your actual stack, issues, and file structure.
5. **GitHub is the source of truth.** Issues, branches, PRs — fully tracked.
6. **Every action is logged.** Status files, log files, learnings — full audit trail.

## License

MIT
