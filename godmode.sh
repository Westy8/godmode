#!/usr/bin/env bash
# ============================================================================
# GODMODE — Shell Launcher
#
# This script is a convenience wrapper. It opens Claude Code in the target
# directory. The actual work happens inside Claude Code via slash commands:
#   /godmode-plan  — Planning phase
#   /godmode-impl  — Implementation phase
#
# Usage:
#   godmode plan [dir]    — Open Claude Code, then run /godmode-plan
#   godmode impl [dir]    — Open Claude Code, then run /godmode-impl
#   godmode status        — Show agent status from filesystem
#   godmode stop          — Kill tmux session (fallback mode only)
#   godmode               — Show help
# ============================================================================

set -euo pipefail

GODMODE_VERSION="1.0.0"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

banner() {
  echo ""
  echo -e "${PURPLE}${BOLD}"
  echo "  ╔══════════════════════════════════════════════╗"
  echo "  ║              G O D M O D E                   ║"
  echo "  ║     Autonomous Multi-Agent Coding            ║"
  echo "  ║              v${GODMODE_VERSION}                          ║"
  echo "  ╚══════════════════════════════════════════════╝"
  echo -e "${NC}"
}

check_deps() {
  local missing=()
  command -v claude >/dev/null 2>&1 || missing+=("claude (Claude Code CLI)")
  command -v gh     >/dev/null 2>&1 || missing+=("gh (GitHub CLI)")
  command -v git    >/dev/null 2>&1 || missing+=("git")
  command -v jq     >/dev/null 2>&1 || missing+=("jq")

  if [ ${#missing[@]} -gt 0 ]; then
    echo -e "${RED}Missing dependencies:${NC}"
    for dep in "${missing[@]}"; do
      echo -e "  ${RED}✗${NC} $dep"
    done
    echo ""
    echo "Install missing tools and try again."
    exit 1
  fi

  if ! gh auth status >/dev/null 2>&1; then
    echo -e "${RED}GitHub CLI not authenticated. Run: gh auth login${NC}"
    exit 1
  fi
}

# ============================================================================
# PLAN — Opens Claude Code for the planning phase
# ============================================================================
cmd_plan() {
  local project_dir="${1:-.}"
  project_dir="$(cd "$project_dir" && pwd)"

  echo -e "${CYAN}Opening Claude Code for GODMODE planning...${NC}"
  echo -e "${BLUE}Project: ${BOLD}$project_dir${NC}"
  echo ""
  echo -e "${YELLOW}Once Claude Code opens, type:${NC}"
  echo -e "${BOLD}  /godmode-plan${NC}"
  echo ""
  echo -e "${YELLOW}Claude will scan your codebase, interview you for context,${NC}"
  echo -e "${YELLOW}create GitHub issues, and generate agent skill files.${NC}"
  echo ""

  cd "$project_dir"
  claude --dangerously-skip-permissions
}

# ============================================================================
# IMPL — Opens Claude Code for the implementation phase
# ============================================================================
cmd_impl() {
  local project_dir="${1:-.}"
  project_dir="$(cd "$project_dir" && pwd)"

  # Quick validation before opening Claude
  if [ ! -f "$project_dir/.godmode/config.json" ]; then
    echo -e "${RED}No .godmode/config.json found.${NC}"
    echo -e "Run ${BOLD}godmode plan${NC} first, then type ${BOLD}/godmode-plan${NC} inside Claude Code."
    exit 1
  fi

  local missing=0
  for agent in orchestrator developer qa merge engineer; do
    if [ ! -f "$project_dir/.godmode/skills/$agent/SKILL.md" ]; then
      echo -e "${RED}Missing: .godmode/skills/$agent/SKILL.md${NC}"
      missing=1
    fi
  done

  if [ "$missing" -eq 1 ]; then
    echo -e "Run ${BOLD}godmode plan${NC} first to generate skill files."
    exit 1
  fi

  echo -e "${CYAN}Opening Claude Code for GODMODE implementation...${NC}"
  echo -e "${BLUE}Project: ${BOLD}$project_dir${NC}"
  echo ""
  echo -e "${YELLOW}Once Claude Code opens, type:${NC}"
  echo -e "${BOLD}  /godmode-impl${NC}"
  echo ""
  echo -e "${YELLOW}Claude becomes the Orchestrator and spawns agents via Agent Teams.${NC}"
  echo ""

  # Show quick status
  local issue_count
  issue_count=$(cd "$project_dir" && gh issue list --label godmode --state open --json number 2>/dev/null | jq length 2>/dev/null || echo "?")
  echo -e "  Open issues: ${BOLD}$issue_count${NC}"

  local total_learnings=0
  for agent in orchestrator developer qa merge engineer; do
    local count
    count=$(grep -c "^### " "$project_dir/.godmode/learnings/${agent}.md" 2>/dev/null || echo "0")
    total_learnings=$((total_learnings + count))
  done
  if [ "$total_learnings" -gt 0 ]; then
    echo -e "  Learnings:   ${BOLD}$total_learnings entries${NC} (agents will read on startup)"
  fi
  echo ""

  cd "$project_dir"
  claude --dangerously-skip-permissions
}

# ============================================================================
# STATUS — Show current agent status from filesystem
# ============================================================================
cmd_status() {
  if [ ! -d ".godmode/status" ]; then
    echo -e "${RED}No GODMODE session found in current directory.${NC}"
    exit 1
  fi

  echo -e "${BOLD}Agent Status:${NC}"
  echo ""
  for agent in orchestrator developer qa merge engineer; do
    if [ -f ".godmode/status/${agent}.json" ]; then
      local status progress
      status=$(jq -r '.status // "unknown"' ".godmode/status/${agent}.json" 2>/dev/null || echo "unknown")
      progress=$(jq -r '.progress // "—"' ".godmode/status/${agent}.json" 2>/dev/null || echo "—")

      local icon="⚪"
      case "$status" in
        working|running|reviewing) icon="🟢" ;;
        done) icon="✅" ;;
        blocked|error) icon="🔴" ;;
        waiting|idle|initializing) icon="🟡" ;;
      esac

      printf "  %s %-14s %-14s %s\n" "$icon" "${agent}" "[$status]" "$progress"
    fi
  done

  echo ""
  echo -e "${BOLD}Learnings:${NC}"
  for agent in orchestrator developer qa merge engineer; do
    if [ -f ".godmode/learnings/${agent}.md" ]; then
      local count
      count=$(grep -c "^### " ".godmode/learnings/${agent}.md" 2>/dev/null || echo "0")
      echo "  ${agent}: $count entries"
    fi
  done

  echo ""
}

# ============================================================================
# STOP — Show how to stop the Agent Team
# ============================================================================
cmd_stop() {
  echo -e "${YELLOW}Agent Teams are managed by the Orchestrator inside Claude Code.${NC}"
  echo -e "To stop: close the Claude Code session or press Ctrl+C in it."
  echo ""
  echo -e "Learnings preserved: .godmode/learnings/"
  echo -e "Logs preserved:      .godmode/logs/"
}

# ============================================================================
# MAIN
# ============================================================================
main() {
  local cmd="${1:-}"

  banner

  case "$cmd" in
    plan)
      check_deps
      shift
      cmd_plan "${1:-.}"
      ;;
    impl)
      check_deps
      shift
      cmd_impl "${1:-.}"
      ;;
    status)
      cmd_status
      ;;
    stop)
      cmd_stop
      ;;
    *)
      echo -e "  ${BOLD}Workflow:${NC}"
      echo ""
      echo -e "    ${BOLD}Step 1:${NC} ${CYAN}godmode plan${NC}"
      echo -e "           Opens Claude Code. Type ${BOLD}/godmode-plan${NC} inside."
      echo -e "           Claude scans codebase, interviews you, creates issues + skills."
      echo ""
      echo -e "    ${BOLD}Step 2:${NC} Review the plan"
      echo -e "           Check GitHub issues, PRD, and .godmode/skills/ files."
      echo ""
      echo -e "    ${BOLD}Step 3:${NC} ${CYAN}godmode impl${NC}"
      echo -e "           Opens Claude Code. Type ${BOLD}/godmode-impl${NC} inside."
      echo -e "           Claude becomes Orchestrator, spawns agents via Agent Teams."
      echo ""
      echo -e "  ${BOLD}Utilities:${NC}"
      echo ""
      echo -e "    ${CYAN}godmode status${NC}  — Show agent status and learnings"
      echo -e "    ${CYAN}godmode stop${NC}    — How to stop agents"
      echo ""
      ;;
  esac
}

main "$@"
