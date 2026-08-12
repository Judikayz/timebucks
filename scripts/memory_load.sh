#!/usr/bin/env bash
#
# memory_load.sh — pull the latest project memory from GitHub and point you at
# the freshest context. Runs anywhere with git+sh (Termux, Modal, Lightning,
# Kaggle) — no interactive auth needed if the remote is public or creds/GH_TOKEN
# are pre-configured.
#
# Usage:
#   ./scripts/memory_load.sh             # pull + show newest conversation
#   ./scripts/memory_load.sh --quiet     # pull only, no output

set -euo pipefail
cd "$(dirname "$0")/.."

QUIET="no"
if [[ "${1:-}" == "--quiet" ]]; then
  QUIET="yes"
fi

echo "== pulling latest project memory =="
git pull --ff-only origin main

if [[ "$QUIET" == "yes" ]]; then
  exit 0
fi

echo
echo "== memory state =="
newest="$(ls -1t conversations/*.md 2>/dev/null | grep -v README.md | head -n1 || true)"
if [[ -n "$newest" ]]; then
  echo "newest session summary: $newest"
  echo
  echo "--- $newest ---"
  cat "$newest"
else
  echo "no session summaries yet (conversations/ has only README.md)"
fi
echo
echo "canonical project memory: AGENTS.md (read it too)"
