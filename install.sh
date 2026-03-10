#!/usr/bin/env bash
# ============================================================================
# GODMODE Installer
# ============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GODMODE_ROOT="$(dirname "$SCRIPT_DIR")"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${BLUE}${BOLD}Installing GODMODE...${NC}"
echo ""

# 1. Make scripts executable
chmod +x "$GODMODE_ROOT/scripts/"*.sh
echo -e "${GREEN}✓${NC} Scripts are executable"

# 2. Install Claude Code slash commands (both plan and impl)
CLAUDE_COMMANDS_DIR="$HOME/.claude/commands"
mkdir -p "$CLAUDE_COMMANDS_DIR"

cp "$GODMODE_ROOT/commands/godmode-plan.md" "$CLAUDE_COMMANDS_DIR/godmode-plan.md"
cp "$GODMODE_ROOT/commands/godmode-impl.md" "$CLAUDE_COMMANDS_DIR/godmode-impl.md"

# Also keep old godmode.md as alias to plan
if [ -f "$GODMODE_ROOT/commands/godmode.md" ]; then
  cp "$GODMODE_ROOT/commands/godmode.md" "$CLAUDE_COMMANDS_DIR/godmode.md"
fi

echo -e "${GREEN}✓${NC} Installed slash commands:"
echo -e "    /godmode-plan  — Planning & context phase"
echo -e "    /godmode-impl  — Launch agent swarm"

# 3. Install default skill templates
CLAUDE_SKILLS_DIR="$HOME/.claude/skills"
mkdir -p "$CLAUDE_SKILLS_DIR"
for agent in orchestrator developer qa merge engineer; do
  mkdir -p "$CLAUDE_SKILLS_DIR/godmode-$agent"
  cp "$GODMODE_ROOT/skills/$agent/SKILL.md" "$CLAUDE_SKILLS_DIR/godmode-$agent/SKILL.md"
done
echo -e "${GREEN}✓${NC} Installed agent skill templates to $CLAUDE_SKILLS_DIR"

# 4. Copy prompt templates
mkdir -p "$CLAUDE_SKILLS_DIR/godmode-prompts"
cp "$GODMODE_ROOT/prompts/"*.md "$CLAUDE_SKILLS_DIR/godmode-prompts/"
echo -e "${GREEN}✓${NC} Installed prompt templates"

# 5. Add shell functions
SHELL_RC=""
if [ -f "$HOME/.zshrc" ]; then
  SHELL_RC="$HOME/.zshrc"
elif [ -f "$HOME/.bashrc" ]; then
  SHELL_RC="$HOME/.bashrc"
fi

if [ -n "$SHELL_RC" ]; then
  # Remove old GODMODE block if present (clean reinstall)
  if grep -q "# GODMODE" "$SHELL_RC" 2>/dev/null; then
    # Use sed to remove the old block
    sed -i.bak '/# GODMODE/,/^$/d' "$SHELL_RC"
    rm -f "${SHELL_RC}.bak"
  fi

  cat >> "$SHELL_RC" << 'SHELL_BLOCK'

# GODMODE — Autonomous AI Coding Workflow
export GODMODE_DIR="__GODMODE_ROOT__"
godmode() {
  bash "$GODMODE_DIR/scripts/godmode.sh" "$@"
}
godmode-plan() {
  bash "$GODMODE_DIR/scripts/godmode.sh" plan "${1:-.}"
}
godmode-impl() {
  bash "$GODMODE_DIR/scripts/godmode.sh" impl "${1:-}"
}

SHELL_BLOCK

  # Replace placeholder with actual path
  sed -i.bak "s|__GODMODE_ROOT__|$GODMODE_ROOT|g" "$SHELL_RC"
  rm -f "${SHELL_RC}.bak"

  echo -e "${GREEN}✓${NC} Added shell functions to $SHELL_RC:"
  echo -e "    godmode plan   — Planning phase"
  echo -e "    godmode impl   — Implementation phase"
  echo -e "    godmode status — Agent status"
  echo -e "    godmode stop   — Kill agents"
  echo -e "${YELLOW}  Run 'source $SHELL_RC' or restart your terminal${NC}"
else
  echo -e "${YELLOW}⚠${NC} Could not find .zshrc or .bashrc"
  echo "  Add this to your shell config manually:"
  echo ""
  echo "  export GODMODE_DIR=\"$GODMODE_ROOT\""
  echo "  godmode() { bash \"\$GODMODE_DIR/scripts/godmode.sh\" \"\$@\"; }"
fi

# 6. Verify dependencies
echo ""
echo -e "${BLUE}Checking dependencies...${NC}"
dep_missing=0
for cmd in claude tmux gh git jq; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} $cmd"
  else
    echo -e "  ${RED}✗${NC} $cmd ${RED}(required)${NC}"
    dep_missing=1
  fi
done

if [ "$dep_missing" -eq 1 ]; then
  echo ""
  echo -e "${YELLOW}Some dependencies are missing. Install them before using GODMODE.${NC}"
fi

echo ""
echo -e "${GREEN}${BOLD}GODMODE installed!${NC}"
echo ""
echo -e "${BOLD}How to use:${NC}"
echo ""
echo -e "  1. ${CYAN}cd your-project${NC}"
echo -e "  2. ${CYAN}claude --dangerously-skip-permissions${NC}"
echo -e "  3. Type ${BOLD}/godmode-plan${NC}  inside Claude Code"
echo -e "     → Claude interviews you, creates issues & agent skill files"
echo -e "  4. Review the plan (issues, PRD, .godmode/skills/)"
echo -e "  5. Type ${BOLD}/godmode-impl${NC}  inside Claude Code"
echo -e "     → Claude becomes Orchestrator, spawns agents via Agent Teams"
echo ""
echo -e "${BOLD}Shell shortcuts (just open Claude Code for you):${NC}"
echo -e "  ${CYAN}godmode plan${NC}    — Opens Claude Code → you type /godmode-plan"
echo -e "  ${CYAN}godmode impl${NC}    — Opens Claude Code → you type /godmode-impl"
echo -e "  ${CYAN}godmode status${NC}  — Show agent status from filesystem"
echo -e "  ${CYAN}godmode stop${NC}    — How to stop agents"
echo ""
