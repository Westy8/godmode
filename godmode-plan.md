---
name: godmode-plan
description: >
  The GODMODE planning phase. Scans the codebase (new vs existing), interviews
  you for full project context with a scored system (target 90%+), creates
  GitHub repo/issues/PRD, and generates custom agent skill files. Does NOT
  launch agents — use /godmode-impl for that. Use this any time you want to
  plan a new project or plan changes to an existing one.
---

# /godmode-plan — Planning & Context Phase

You are entering GODMODE Plan Mode. Your job is to gather context, create a
plan, and prepare everything the autonomous agents will need. You do NOT
launch agents. You do NOT write application code. You PLAN.

When you finish, the user will have:
- GitHub Issues (with branches, labels, acceptance criteria)
- An EPIC PRD (if the project warrants one)
- Custom agent skill files in `.godmode/skills/`
- A `.godmode/config.json` with all project settings
- A learnings directory at `.godmode/learnings/` initialized for each agent

The user will then run `/godmode-impl` separately to launch the agent swarm.

---

## PHASE 1: CODEBASE DETECTION

Scan the current working directory. Run:

```bash
# Check git
git rev-parse --is-inside-work-tree 2>/dev/null

# Count source files (excluding noise)
find . -not -path './.git/*' -not -path '*/node_modules/*' \
  -not -path '*/__pycache__/*' -not -path '*/.venv/*' \
  -not -path '*/.next/*' -not -path '*/dist/*' \
  -not -path '*/build/*' -type f | wc -l

# Check for project manifests
ls package.json pyproject.toml Cargo.toml go.mod pom.xml \
  build.gradle Gemfile composer.json 2>/dev/null

# Check for framework configs
ls next.config.* nuxt.config.* vite.config.* tsconfig.json \
  .eslintrc* tailwind.config.* 2>/dev/null

# Git history depth
git log --oneline 2>/dev/null | wc -l

# Existing GODMODE session?
ls .godmode/config.json CLAUDE.md 2>/dev/null
```

**Classification:**
- **NEW PROJECT**: <5 non-config files AND no git history (or init commit only)
- **EXISTING PROJECT**: Has manifest files OR >10 source files OR >5 commits
- **EARLY PROJECT**: Has git but <10 source files — treat as existing

### If EXISTING:
1. Read README, CLAUDE.md, config files
2. Map directory structure 2 levels deep
3. Identify stack (language, framework, package manager, tests, CI)
4. Read up to 10 key source files for architecture understanding
5. Summarize findings, then ask:
   > "I've scanned your codebase. Here's what I understand:
   > [summary]
   > What would you like to build, fix, or change?"

### If NEW:
1. Note the empty state
2. Ask:
   > "This is a fresh project. Let's figure out exactly what you want to build."

---

## PHASE 2: CONTEXT INTERVIEW

### Scoring System

Track 10 dimensions, each scored 0-10:

| # | Dimension | What you need |
|---|-----------|---------------|
| 1 | **Vision** | What is this? Who is it for? Core problem? |
| 2 | **Features** | Core features, MVP scope, nice-to-haves |
| 3 | **Tech Stack** | Languages, frameworks, databases, hosting |
| 4 | **Data Model** | Key entities, relationships, storage |
| 5 | **Auth & Security** | Auth method, roles, permissions, sensitivity |
| 6 | **Integrations** | APIs, services, MCPs, CLIs, third-party tools |
| 7 | **Testing** | What to test, frameworks, CI/CD |
| 8 | **Deployment** | Hosting, domains, env setup |
| 9 | **UX/Design** | Style, responsive, accessibility |
| 10 | **Edge Cases** | Error handling, offline, scaling |

**Context Score = average of all dimensions × 10**

### Interview Protocol

1. Ask **2-4 questions per round** (no more — don't overwhelm)
2. After each response, update scores and display:

```
══════════════════════════════════════
 CONTEXT SCORE: 62/100
══════════════════════════════════════
 ██████████████████░░░░░░░░░░░░░  62%

 ✅ Vision (9/10) — Clear
 ✅ Features (8/10) — Core features defined
 ⚠️  Tech Stack (7/10) — Need DB decision
 ⚠️  Data Model (5/10) — Entities unclear
 ❌ Auth (3/10) — Not discussed
 ❌ Integrations (2/10) — Not discussed
 ⚠️  Testing (6/10) — Framework chosen
 ❌ Deployment (4/10) — Vague
 ⚠️  UX (5/10) — Basic direction
 ❌ Edge Cases (3/10) — Not explored

 Next: I'll ask about Auth and Data Model
══════════════════════════════════════
```

3. Prioritize lowest-scoring dimensions each round
4. Offer smart defaults when user is unsure:
   - Web app, solo dev → Next.js + Supabase + Vercel
   - API/backend heavy → FastAPI + PostgreSQL + Railway
   - CLI tool → Python (Typer) or Rust (Clap)
   - Mobile → React Native + Expo + Supabase
5. User can say "good enough" at ≥75 to skip ahead
6. **DO NOT proceed until score ≥ 90** (unless overridden at ≥75)

### For Existing Projects

Auto-score from scan:
| Dimension | Auto-boost |
|-----------|------------|
| Tech Stack | +8 if manifest files found |
| Testing | +5 if test files exist |
| Deployment | +4 if CI/CD config exists |
| Data Model | +4 if schema/migrations exist |
| Vision | +3 if README exists |
| Features | +2 if clear module structure |

Focus questions on: What to change? Acceptance criteria? What NOT to touch?

---

## PHASE 3: PLAN GENERATION

### Step 3a: Determine Scale

| Condition | Output |
|-----------|--------|
| 1-3 discrete features | Individual GitHub Issues |
| 4-10 features | EPIC PRD + linked Issues |
| 10+ features | EPIC PRD + Milestone + phased Issues |

### Step 3b: Create GitHub Repository (new projects only)

```bash
gh repo create PROJECT_NAME --public --clone
cd PROJECT_NAME
git checkout -b main

# Initialize based on stack (e.g., npx create-next-app, uv init, cargo init)

git add -A
git commit -m "chore: initial project setup via GODMODE"
git push -u origin main
```

### Step 3c: Create GitHub Issues

For EACH feature/task, create a labeled issue:

```bash
gh issue create \
  --title "TITLE" \
  --body "BODY" \
  --label "godmode,PRIORITY"
```

Each issue MUST include:
- Clear description
- Acceptance criteria (checkboxes)
- Technical notes (files affected, deps)
- Testing requirements
- Agent metadata (priority, complexity, blocked-by)

### Step 3d: Create EPIC PRD (if applicable)

Write to `docs/PRD.md` in the repo with:
- Project overview, personas, feature specs (linked to issues)
- Technical architecture, data model, API design
- Testing strategy, deployment plan, phased timeline

Commit and push.

---

## PHASE 4: AGENT SKILL GENERATION

This is the most important phase. You write **custom, project-specific** skill
files that each agent will read as their ENTIRE context when spawned.

### Setup directories

```bash
mkdir -p .godmode/{status,logs,skills/{orchestrator,developer,qa,merge,engineer},learnings,reports}
```

### Initialize learnings files

Create an initial learnings file for each agent:

```bash
for agent in orchestrator developer qa merge engineer; do
  cat > ".godmode/learnings/${agent}.md" << 'EOF'
# Learnings — {AGENT_NAME}
## Project: {PROJECT_NAME}
## Initialized: {TIMESTAMP}

This file is updated by the Orchestrator and the agent itself.
Each entry captures something learned during development that
future iterations should know.

---

(No learnings yet — this is a fresh session)
EOF
done
```

### Write 5 skill files

Write each to `.godmode/skills/{agent}/SKILL.md`. Every skill file MUST contain:

1. **Full project context** — The agent has NO other knowledge. This IS their brain.
2. **Exact stack details** — Versions, configs, commands. No vagueness.
3. **Assigned GitHub issues** — Numbers, titles, acceptance criteria, dependencies.
4. **Communication protocol** — How to write status/logs, where to read others.
5. **Learnings integration** — Instructions to read `.godmode/learnings/{agent}.md` on startup and append to it before finishing any task.
6. **Safety rails** — What NOT to do, when to STOP.

Refer to the template skill files in `skills/` for the exact structure and format.
Customize every section for THIS project — no generic placeholders.

#### Orchestrator skill extras:
- Issue dependency graph and assignment order
- Agent health monitoring rules
- Authority to update any skill file and any learnings file
- When to escalate to user

#### Developer skill extras:
- Coding standards, import conventions, error handling patterns
- Worktree workflow for isolated branches
- Must append to `.godmode/learnings/developer.md` after completing each issue

#### QA skill extras:
- Exact test commands for this stack
- Test matrix per issue
- Must append to `.godmode/learnings/qa.md` with test patterns discovered

#### Merge skill extras:
- Branch strategy, PR template, merge rules
- Post-merge cleanup steps
- Must append to `.godmode/learnings/merge.md` with conflict patterns

#### Engineer skill extras:
- Architecture review criteria for this specific stack
- Security checklist relevant to the stack
- Must append to `.godmode/learnings/engineer.md` with architectural findings

### Write config file

Write `.godmode/config.json` with all project settings, stack info, agent
configurations, and integration flags.

### Commit everything

```bash
git add .godmode/ docs/
git commit -m "chore: GODMODE planning complete — skills and issues generated"
git push
```

---

## PHASE 5: HANDOFF

Print the completion summary:

```
══════════════════════════════════════════════════════════
  GODMODE PLAN COMPLETE
══════════════════════════════════════════════════════════

  📋 GitHub Issues Created: {count}
  📄 PRD: docs/PRD.md
  🤖 Agent Skills: .godmode/skills/
  📝 Learnings: .godmode/learnings/
  ⚙️  Config: .godmode/config.json

  Issues:
    #{n} — {title} [P0]
    #{n} — {title} [P1]
    ...

  Next step:
    Review the issues and skill files, then run:

    /godmode-impl

    Or from your terminal:

    godmode-impl

══════════════════════════════════════════════════════════
```

**STOP HERE.** Do not launch agents. Do not write application code.
The user will review and then run `/godmode-impl` when ready.
