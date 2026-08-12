# conversations/ — Cross-Session Session Summaries

This directory holds concise markdown summaries of OpenCode working sessions so
a new session can pick up exactly where the last one stopped. The canonical
project memory is `AGENTS.md` (at the repo root); these files are the
per-session delta that builds on it.

## Naming

- `YYYY-MM-DD-short-topic.md` (e.g. `2026-08-11-github-memory-setup.md`)
- Newest file = freshest context.

## Workflow

- **Session start:** run `../scripts/memory_load.sh` (or read the newest file in
  this directory) first, then `../AGENTS.md`, before doing any work.
- **Session end (or when a chunk of work wraps up):** write a new summary file
  here, then run `../scripts/memory_sync.sh [--push] "<short topic>"` to commit
  (and optionally push) memory changes only. The script stages nothing but
  `AGENTS.md` / `README.md` / `conversations/` / `scripts/`, never app code.
  Pushing is explicit: `--push` or `MEMORY_SYNC_PUSH=1`.

## Format (keep under ~50 lines)

1. `#` title with date + topic
2. Goal — what the session set out to do
3. What was done — files touched, changes, decisions made
4. Current state — one short paragraph
5. Next steps / open questions
6. Gotchas or commands that mattered

## Rules

- Reference AGENTS.md for the blueprint; do not repeat it here.
- **Never** put secrets in these files: no tokens, API keys, passwords,
  `VAULT_KEY`, or `.env` contents.
- Do not rewrite/delete old summaries; a newer one simply builds on earlier
  ones.
