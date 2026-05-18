#!/usr/bin/env bash
set -Eeuo pipefail

# One-click, non-destructive Codex chat recovery helper.
# It gathers the common causes of a stuck/unresponsive Codex conversation and
# optionally upgrades the Codex CLI when npm is available.

UPGRADE_CODEX=false
SKIP_NETWORK=false

usage() {
  cat <<'USAGE'
Usage: ./scripts/codex_chat_repair.sh [--upgrade-codex] [--skip-network]

Checks common causes for a Codex/ChatGPT agent conversation that no longer responds:
  - local Git/repository state
  - Node.js/npm/Codex CLI availability
  - OpenAI API key presence without printing secrets
  - connectivity to OpenAI status/API endpoints
  - recommended recovery steps for the Codex web app and CLI

Options:
  --upgrade-codex  Run: npm install -g @openai/codex
  --skip-network   Do not run network connectivity checks
  -h, --help       Show this help
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --upgrade-codex) UPGRADE_CODEX=true ;;
    --skip-network) SKIP_NETWORK=true ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
  shift
done

section() { printf '\n==> %s\n' "$1"; }
ok() { printf '✅ %s\n' "$1"; }
warn() { printf '⚠️  %s\n' "$1"; }
fail() { printf '❌ %s\n' "$1"; }

command_exists() { command -v "$1" >/dev/null 2>&1; }

section "Codex conversation repair checklist"
printf 'Current directory: %s\n' "$(pwd)"
printf 'Timestamp (UTC): %s\n' "$(date -u +'%Y-%m-%dT%H:%M:%SZ')"

section "Repository state"
if command_exists git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  ok "Inside a Git repository"
  printf 'Branch: %s\n' "$(git branch --show-current 2>/dev/null || echo 'unknown')"
  if [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then
    warn "Working tree has uncommitted changes; save them before restarting or resetting Codex sessions."
    git status --short
  else
    ok "Working tree is clean"
  fi
else
  warn "Not inside a Git repository; Codex is safer and more effective when the project is version controlled."
fi

section "Local Codex CLI environment"
if command_exists node; then
  ok "node: $(node --version)"
else
  warn "node is not installed or not on PATH. Codex CLI installation requires Node.js/npm."
fi

if command_exists npm; then
  ok "npm: $(npm --version)"
else
  warn "npm is not installed or not on PATH."
fi

if command_exists codex; then
  ok "codex command found: $(command -v codex)"
  codex --version 2>/dev/null || warn "codex exists but did not print a version."
else
  warn "codex command not found. If you use Codex CLI, install it with: npm install -g @openai/codex"
fi

if [[ -n "${OPENAI_API_KEY:-}" ]]; then
  ok "OPENAI_API_KEY is set (value hidden)."
else
  warn "OPENAI_API_KEY is not set. Codex CLI API-key auth will not work until you export it or sign in another supported way."
fi

if [[ "$UPGRADE_CODEX" == true ]]; then
  section "Upgrading Codex CLI"
  if command_exists npm; then
    npm install -g @openai/codex
    ok "Codex CLI upgrade command completed."
  else
    fail "Cannot upgrade Codex CLI because npm is unavailable."
  fi
fi

section "Network checks"
if [[ "$SKIP_NETWORK" == true ]]; then
  warn "Skipped network checks by request."
elif command_exists curl; then
  if curl -fsS --max-time 10 https://status.openai.com/api/v2/status.json >/tmp/openai_status.json; then
    ok "OpenAI status endpoint reachable."
    if command_exists python3; then
      python3 - <<'PY'
import json
from pathlib import Path
try:
    data = json.loads(Path('/tmp/openai_status.json').read_text())
    status = data.get('status', {})
    print(f"OpenAI status: {status.get('description', 'unknown')} ({status.get('indicator', 'unknown')})")
except Exception as exc:
    print(f"Could not parse OpenAI status JSON: {exc}")
PY
    fi
  else
    warn "Could not reach OpenAI status endpoint; try a different network, disable VPN/proxy, or retry later."
  fi

  if curl -fsS --max-time 10 https://api.openai.com/v1/models >/tmp/openai_models.json 2>/tmp/openai_models.err; then
    ok "OpenAI API endpoint reachable and authenticated."
  else
    code=$?
    if grep -qi '401\|Unauthorized' /tmp/openai_models.err /tmp/openai_models.json 2>/dev/null; then
      warn "OpenAI API endpoint is reachable, but authentication failed or no API key was provided."
    else
      warn "OpenAI API endpoint check failed (curl exit $code). Check network, proxy, DNS, or firewall settings."
    fi
  fi
else
  warn "curl is unavailable; cannot run network checks."
fi

section "Immediate recovery actions"
cat <<'ACTIONS'
1. If a Codex task disappeared from the list: confirm the same ChatGPT/Codex account and workspace, clear repo/environment/branch/status filters, and check the archived tab.
2. Search browser history for the task title, repo, branch, or Codex URL; if you find the old task URL, open it directly.
3. Check GitHub for recent branches, commits, or PRs from that task; pushed work can usually be recovered from the repository even if the Codex task card is missing.
4. If Codex web is stuck: click Stop/Regenerate, then refresh the tab. If still stuck, open the task in a new browser/private window.
5. If the conversation is very long or still missing: start a new Codex task and paste the last objective plus the repository path/branch.
6. If Codex CLI is stuck: stop the process, run this script, upgrade with --upgrade-codex, then restart Codex from the repository root.
7. If network checks warn: disable VPN/proxy/security DNS temporarily or switch networks.
8. If the issue persists across browsers/devices/networks: collect the task title, repo, branch, last-seen time, account/workspace, browser console errors, and this script output for support.
ACTIONS

ok "Repair checklist completed."
