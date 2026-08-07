# HANDOVER.md — AutoQuote

Living state-of-the-build doc. **Read this first** in any new session — it says where we are right
now, in one place, so picking the project back up doesn't mean re-deriving state from git log.
Updated every time a branch merges into `main` (see the `handover` skill).

## Current state
- **Slice:** none started yet. Planning docs are in; Slice 0 (Terraform foundation + web shell) has
  not begun.
- **On `main`:** planning docs only (`docs/` — PROBLEM.md, AGENTS.md, WORKFLOW.md, MANIFEST.md,
  CLAUDE.md, slice specs, architecture diagrams). No infra, no app code yet.
- **Open branch:** none. Working tree clean, `main` up to date with `origin/main`.

## Next up
- Branch `slice-0-foundation` off `main`, start Slice 0: Terraform state bootstrap
  (`infra/bootstrap/`), then resource groups in order (networking → Cognito → RDS → S3/CloudFront →
  EventBridge → API Gateway/Lambda → observability), then the SPA auth shell. See
  `docs/specs/slice-0-foundation.md` and the approved plan for detail.
- End of slice: demonstrate, `terraform destroy`, then run the interview drill (WORKFLOW.md step 10)
  before starting Slice 1.
- **Still-open decision:** whether to move `PROBLEM.md`/`AGENTS.md`/`WORKFLOW.md`/`MANIFEST.md`/
  `specs/` from `docs/` to repo root, so root `CLAUDE.md` is auto-loaded by Claude Code each
  session (currently it isn't, since it lives under `docs/`). Not yet actioned — ask before doing it.

## Merge log (most recent first)
### 2026-08-07 — direct commit on `main` (no branch, PR #1's follow-up)
Added a step 10 "interview drill" to `WORKFLOW.md` and a matching line to `docs/CLAUDE.md`: after
each slice's happy-path demo and `terraform destroy`, run a timed-feeling mock coding + AWS
system-design (+ occasional culture) interview on what was just built, before moving on. Landed
directly on `main` rather than via a branch — a one-off deviation from the branch-per-slice rule.

### 2026-08-07 — `docs/handover-process` → `main` (PR #1)
Added this `HANDOVER.md` file and the `handover` skill that keeps it current after every merge.

### 2026-08-07 — `feat/initial-docs-and-specs` → `main`
Initial import of the AutoQuote planning docs (problem brief, architecture, workflow, slice specs,
diagrams). No code. Landed directly on `main` (branch and `main` were pushed at the same commit, so
no reviewable PR diff was possible).
