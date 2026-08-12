# 2026-08-12 — Portable project-memory system (memory sync/load tooling)

## Goal

Give this repo the same portable project-memory system as the other repos:
AGENTS.md + conversations/ + scripts, synced through GitHub, working across
Termux, Modal, Lightning AI, and Kaggle.

## What was done

- Created `AGENTS.md` — project-specific canonical memory (static landing page,
  layout, run/verify, cross-session workflow, security, git notes).
- Created `conversations/README.md` + this summary.
- Created `scripts/memory_sync.sh` — stages ONLY the memory surface
  (`AGENTS.md`, `README.md`, `conversations/`), fail-closed secret scan, commit
  `docs(memory): <topic>`, push via stored creds or `GH_TOKEN`. Push requires
  `--push` or `MEMORY_SYNC_PUSH=1`.
- Created `scripts/memory_load.sh` — `git pull --ff-only origin main`, then
  prints the newest conversation summary + points at AGENTS.md.
- Added minimal `README.md` and `.gitignore` (repo had neither).

## Current state

Memory workflow is scripted and documented. Nothing was committed or pushed yet
— awaiting user approval.

## Next steps / open questions

- Approve the initial commit + push (`scripts/memory_sync.sh --push "<topic>"`),
  after committing the `.gitignore` change separately (it is outside the memory
  surface, so the memory script's mixed-worktree guard would block it).

## Gotchas / commands that mattered

- `credential.helper=store` is configured; remote is
  `https://github.com/Judikayz/timebucks.git`.
- Secret scan matches secret *shapes* (ghp_/gho_…, `KEY=value`, long strings),
  not prose words like "token", to avoid false positives in our own docs.
- No deployment workflow exists in this repo yet — none added.
