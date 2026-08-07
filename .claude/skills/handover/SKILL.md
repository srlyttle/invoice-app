---
name: handover
description: Update HANDOVER.md whenever a branch merges into main on this repo (AutoQuote / invoice-app). Trigger this after completing any git merge, PR merge, or when the user says "merge this branch" / "merge to main" / "that's merged" — before starting new work on top of it. Also trigger at the start of a session to check HANDOVER.md is current.
---

# Handover update

This repo runs a strict one-slice-at-a-time, branch-per-feature workflow (see `docs/WORKFLOW.md`
and the repo's `CLAUDE.md`). `HANDOVER.md` at the repo root is the single place that says "where are
we right now" so a new session doesn't have to re-derive state from git log. Keep it current.

## When to run this
- Immediately after any branch merges into `main` (a PR merge, or a direct merge you performed).
- At the start of a session, sanity-check `HANDOVER.md`'s "Current state" still matches
  `git log main` / `git branch` — if it's drifted, fix it before doing anything else.

## Steps
1. Read `HANDOVER.md`.
2. Update **Current state**: which slice/feature is now on `main`, what's still in progress, what
   branch (if any) is open.
3. Add a new entry at the **top** of **Merge log** (most recent first):
   `### YYYY-MM-DD — <branch> → main (PR #N if there was one)`
   followed by 1–2 plain-language sentences on what shipped — write it for someone picking this up
   cold, not someone who was in this session.
4. Update **Next up** if the actual next step changed.
5. Show the diff and confirm before committing — this repo's rule is no commit without explicit
   go-ahead first, no exceptions.
6. Commit with a conventional commit: `docs: update handover after <branch> merge`.

Keep entries terse — a state log, not a changelog essay. Date format: YYYY-MM-DD.
