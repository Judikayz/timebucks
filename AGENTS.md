# AGENTS.md — timebucks Project Instructions

This file is the persistent project memory for OpenCode (and any other AI agent
that reads it). It is committed to GitHub so it survives across machines and
sessions. Read it every session and follow it.

> **IMPORTANT:** Never write secrets (GitHub tokens, API keys, passwords, `.env`
> contents) into this file, into `conversations/`, or into any committed file.

---

## 1. What this is

timebucks is a static marketing landing page (a single HTML file) promoting
TimeBucks — an app-based way to earn a few dollars a day from your phone. There
is no backend, no build step, and no API: it is plain HTML/CSS/JS in one file.

## 2. Blueprint / architecture

```
timebucks-landing-2.html   — single self-contained landing page
                              (inline CSS + inline JS, Google Fonts CDN)
```

No build system, no framework, no server code, no package.json. Editing is done
directly in the HTML file. It can be served by any static file host.

## 3. Repository layout

```
timebucks-landing-2.html   the entire page
scripts/                   memory tooling (memory_load.sh, memory_sync.sh)
conversations/             per-session summaries for cross-session continuity
```

## 4. Current state

Implemented and functional: a single, self-contained landing page (861 lines),
committed to GitHub on `main`.

Known gaps / next steps (update as things change):

- No hosting workflow configured yet; may be deployed to GitHub Pages / Vercel /
  Netlify or similar later.

## 5. Key decisions & conventions

- **GitHub is the master copy.** Pull from it on whatever platform you run on;
  never treat a local machine as the source of truth.
- **Single-file page:** keep everything in the one HTML file; avoid build tools.
- **Secrets never in code or git.** The page should contain no credentials,
  links, or values meant to be private.
- **Minimalism:** no framework, no backend — static HTML only.

## 6. How to run & verify

Open `timebucks-landing-2.html` directly in a browser, or serve it from any
static file host (e.g. `python -m http.server` in the repo directory). Verify
the page renders and links work.

## 7. Cross-session workflow (conversations/)

This repo keeps a `conversations/` directory of concise markdown summaries so a
new OpenCode session can pick up exactly where the last one stopped.

- **At session start:** read the newest file in `conversations/` first, then
  AGENTS.md, before doing work. On any environment you can run
  `scripts/memory_load.sh` to pull the latest memory and print the newest
  summary automatically.
- **At session end (or when the user wraps up a chunk of work):** write a new
  file `conversations/YYYY-MM-DD-short-topic.md`, then run
  `scripts/memory_sync.sh [--push] "<short topic>"` to commit (and push)
  memory changes only. This script never stages application code.
- **Pushing memory changes is always explicit:** the script requires `--push`
  or `MEMORY_SYNC_PUSH=1`; do not push memory without the user's go-ahead.
- **Format of each summary:**
  1. `#` title with date + topic
  2. Goal / what the session set out to do
  3. What was done (files touched, changes, decisions made)
  4. Current state (one short paragraph)
  5. Next steps / open questions
  6. Any gotchas or commands that mattered
- Keep each file under ~50 lines. Do NOT repeat the full blueprint — reference
  AGENTS.md. Do NOT include secrets or token values.
- Newest file on top of the listing is always the freshest context.

## 8. Security rules (non-negotiable)

1. Never write a GitHub token, API key, password, or `.env` contents into
   AGENTS.md, conversations/, or any file that gets committed.
2. When the user supplies a token, use it for the current action only (e.g. a
   one-time `git push` via the credential helper); do not echo it into files or
   commit it.
3. If asked to "store" a credential in this repo's memory system, decline and
   route it to the environment or a platform secret store instead.
4. Do not embed tokens in the git remote URL; use the credential helper or
   `GH_TOKEN` instead.

## 9. Git & deployment notes

- Remote: `git remote get-url origin` (GitHub). Branch `main` tracks
  `origin/main`. Push auth uses `credential.helper=store` on Termux, or `GH_TOKEN`
  on headless platforms.
- **Memory sync:** use `scripts/memory_sync.sh` (commit-only by default; add
  `--push` to push). It stages only `AGENTS.md` / `README.md` / `conversations/`
  / `scripts/`, hard-fails if a secret-like string is found, and never touches
  app code.
- **Memory load:** run `scripts/memory_load.sh` in any environment to
  `git pull --ff-only origin main` and print the newest conversation summary.
- There is **no deployment workflow** in this repo yet. If one is added later
  (e.g. GitHub Pages / Vercel / Netlify), add a `paths-ignore` guard for
  `AGENTS.md`, `conversations/**`, `README.md`, `scripts/**` so memory-only
  pushes do not trigger it.
- Do NOT commit unless the user explicitly asks.
