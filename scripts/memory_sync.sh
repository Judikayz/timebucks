#!/usr/bin/env bash
#
# memory_sync.sh — commit + push ONLY project-memory files (AGENTS.md +
# README.md + conversations/ + scripts/). Never stages application code.
#
# Usage:
#   ./scripts/memory_sync.sh "Short topic, e.g. 'github memory sync'"   # commit only
#   ./scripts/memory_sync.sh --push "Short topic"                        # commit + push
#   MEMORY_SYNC_PUSH=1 ./scripts/memory_sync.sh "Short topic"            # commit + push
#
# Push auth, in order of preference:
#   1. existing git credential helper (e.g. `credential.helper=store` on Termux)
#   2. $GH_TOKEN env var (headless platforms: Modal / Lightning / Kaggle)
#
# Safety:
#   - Stages ONLY: AGENTS.md, README.md, conversations/**, scripts/** (memory surface).
#   - Hard-fails if any staged content looks like a secret (token/key/VAULT_KEY/.env).
#   - Skips commit/push silently when there is nothing to commit.
#   - Never runs if there are non-memory changes staged (mixed-worktree guard).

set -euo pipefail
cd "$(dirname "$0")/.."

REPO_ROOT="$(pwd)"
MESSAGE="${1:-}"
PUSH="no"
if [[ "${1:-}" == "--push" ]]; then
  PUSH="yes"
  MESSAGE="${2:-}"
fi
if [[ "${MEMORY_SYNC_PUSH:-0}" == "1" ]]; then
  PUSH="yes"
fi

if [[ -z "$MESSAGE" ]]; then
  echo "usage: $0 [--push] \"<short topic>\"" >&2
  echo "       or set MEMORY_SYNC_PUSH=1 to push without --push" >&2
  exit 1
fi

# 1. Nothing dirty → nothing to do.
if [[ -z "$(git status --porcelain)" ]]; then
  echo "no changes to sync"
  exit 0
fi

# 2. Mixed-worktree guard: abort if anything OUTSIDE the memory surface is dirty.
#    Prevents a memory commit from accidentally sweeping up app code.
memory_dirty="$(git status --porcelain -- AGENTS.md README.md conversations/ scripts/)"
non_memory_dirty="$(git status --porcelain -- . ':(exclude)AGENTS.md' ':(exclude)README.md' ':(exclude)conversations/' ':(exclude)scripts/')"
if [[ -z "$memory_dirty" ]]; then
  echo "nothing changed inside the memory surface (AGENTS.md / README.md / conversations/ / scripts/)" >&2
  echo "non-memory changes exist; handle them separately" >&2
  exit 1
fi
if [[ -n "$non_memory_dirty" ]]; then
  echo "ERROR: non-memory files are dirty too. Commit or stash them first:" >&2
  echo "$non_memory_dirty" >&2
  exit 1
fi

# 3. Stage only the memory surface.
git add -- AGENTS.md README.md conversations/ scripts/

# 4. Secret scan on everything we staged (fail closed).
#    Matches secret SHAPES and key=value assignments, not prose words like
#    "token" (our own docs legitimately mention GH_TOKEN etc.).
#    Grep's -I flag skips binary files; -l lists only matching files.
scan_re='(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{20,}|VAULT_[K]EY=[^ ]|(api[_-]?key|secret|password|token|auth)[=:][-A-Za-z0-9_=+/]{16,}|[-A-Za-z0-9_]{40,}'
scan_failed="no"
list="$(mktemp)"
git diff --cached --name-only -z > "$list"
while IFS= read -r -d '' file; do
  if grep -IlqiE "$scan_re" -- "$file" 2>/dev/null; then
    echo "SECRET-SCAN: suspicious content in $file" >&2
    scan_failed="yes"
  fi
done < "$list"
rm -f "$list"

if [[ "$scan_failed" == "yes" ]]; then
  git reset -q -- AGENTS.md README.md conversations/ scripts/
  echo "ABORTED: potential secret detected. Fix and re-run." >&2
  exit 1
fi

# 5. Commit.
git commit -m "docs(memory): $MESSAGE" --quiet
echo "committed: docs(memory): $MESSAGE"

# 6. Push only if explicitly requested.
if [[ "$PUSH" != "yes" ]]; then
  echo "not pushing (use --push or MEMORY_SYNC_PUSH=1)"
  exit 0
fi

if [[ -n "${GH_TOKEN:-}" ]]; then
  # Headless push: use GH_TOKEN without writing it to disk.
  remote="$(git remote get-url origin)"
  echo "pushing via GH_TOKEN to $remote ..."
  git -c http.extraheader="AUTHORIZATION: basic $(printf 'x-access-token:%s' "$GH_TOKEN" | base64 -w0)" push origin HEAD
else
  git push origin HEAD
fi
echo "pushed to origin/main"
