#!/usr/bin/env bash
# Lenny Brain — One-click installer for OpenClaw
set -euo pipefail

AGENT_ID="lenny-brain"
AGENT_NAME="Lenny Brain"
WORKSPACE="$HOME/.openclaw/workspace-$AGENT_ID"
REPO_URL="https://github.com/froleaf/lenny-brain-openclaw.git"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BOLD='\033[1m'
NC='\033[0m'

info()  { echo -e "${GREEN}==>${NC} ${BOLD}$1${NC}"; }
warn()  { echo -e "${YELLOW}==>${NC} $1"; }
error() { echo -e "${RED}==>${NC} $1"; exit 1; }

# --- Preflight checks ---

command -v openclaw >/dev/null 2>&1 || error "OpenClaw is not installed. See https://github.com/openclaw/openclaw"
command -v git >/dev/null 2>&1 || error "git is not installed."

if [ -d "$WORKSPACE" ]; then
  warn "Workspace already exists at $WORKSPACE"
  read -rp "Overwrite? [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }
  rm -rf "$WORKSPACE"
fi

# --- Step 1: Clone ---

info "Cloning repository..."
TMPDIR=$(mktemp -d)
git clone --depth 1 "$REPO_URL" "$TMPDIR/lenny-brain" 2>&1 | tail -1

# --- Step 2: Copy to workspace ---

info "Installing to $WORKSPACE"
mkdir -p "$(dirname "$WORKSPACE")"
cp -r "$TMPDIR/lenny-brain" "$WORKSPACE"
rm -rf "$TMPDIR"

# Initialize runtime directories and files (gitignored, needed at runtime)
mkdir -p "$WORKSPACE/state"
mkdir -p "$WORKSPACE/memory/session_memory"
mkdir -p "$WORKSPACE/inbox/notes" "$WORKSPACE/inbox/processed" "$WORKSPACE/inbox/conversations"
mkdir -p "$WORKSPACE/docs/brain"

# State files
[ -f "$WORKSPACE/state/user-profiles.json" ] || echo '{}' > "$WORKSPACE/state/user-profiles.json"
[ -f "$WORKSPACE/state/subscriptions.json" ] || echo '[]' > "$WORKSPACE/state/subscriptions.json"

# Memory files (append-only JSONL, start empty)
touch "$WORKSPACE/memory/plan_memory.jsonl"
touch "$WORKSPACE/memory/goal_memory.jsonl"
touch "$WORKSPACE/memory/milestone_memory.jsonl"
touch "$WORKSPACE/memory/preference_memory.jsonl"

# Todo list (read-modify-write JSON)
[ -f "$WORKSPACE/memory/todo.json" ] || echo '[]' > "$WORKSPACE/memory/todo.json"

# --- Step 3: Register agent ---

info "Registering agent..."
openclaw agents add --id "$AGENT_ID" --name "$AGENT_NAME" --workspace "$WORKSPACE" 2>/dev/null \
  && echo "  Agent '$AGENT_ID' registered." \
  || warn "Agent '$AGENT_ID' may already be registered, skipping."

# --- Step 4: Bind to messaging platform (optional) ---

echo ""
info "Bind to a messaging platform (optional)"
echo "  Supported: telegram, discord, slack, etc."
read -rp "  Enter platform (or press Enter to skip): " platform

if [ -n "$platform" ]; then
  read -rp "  Enter your $platform account ID: " account_id
  if [ -n "$account_id" ]; then
    openclaw agents bind "$AGENT_ID" "$platform" --account "$account_id" \
      && echo -e "  ${GREEN}Bound to $platform:$account_id${NC}" \
      || warn "Binding failed. You can do this later: openclaw agents bind $AGENT_ID $platform --account <id>"
  fi
else
  echo "  Skipped. Bind later with:"
  echo "  openclaw agents bind $AGENT_ID telegram --account <your-account-id>"
fi

# --- Step 5: Restart gateway ---

echo ""
read -rp "Restart OpenClaw gateway now? [Y/n] " restart
if [[ ! "$restart" =~ ^[Nn]$ ]]; then
  info "Restarting gateway..."
  openclaw gateway restart
fi

# --- Done ---

echo ""
echo -e "${GREEN}${BOLD}Lenny Brain installed successfully!${NC}"
echo ""
echo "  Workspace:  $WORKSPACE"
echo "  Agent ID:   $AGENT_ID"
echo "  Graph:      https://brain-viz-deploy.vercel.app"
echo ""
echo "  Try: @ $AGENT_NAME with a product or growth question."
echo ""
