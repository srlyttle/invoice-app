# HANDOVER.md — AutoQuote

Living state-of-the-build doc. **Read this first** in any new session — it says where we are right
now, in one place, so picking the project back up doesn't mean re-deriving state from git log.
Updated every time a branch merges into `main` (see the `handover` skill).

## Current state
- **Slice:** none started yet. Planning docs are in; Slice 0 (Terraform foundation + web shell) has
  not begun.
- **On `main`:** planning docs only (`docs/` — PROBLEM.md, AGENTS.md, WORKFLOW.md, MANIFEST.md,
  CLAUDE.md, slice specs, architecture diagrams). No infra, no app code yet.
- **Open branch:** `docs/handover-process` — adding this document + the `handover` skill.

## Next up
- Merge `docs/handover-process` into `main`.
- Branch `slice-0-foundation` off `main`, start Slice 0: Terraform state bootstrap
  (`infra/bootstrap/`), then resource groups in order (networking → Cognito → RDS → S3/CloudFront →
  EventBridge → API Gateway/Lambda → observability), then the SPA auth shell. See
  `docs/specs/slice-0-foundation.md` and the approved plan for detail.
- **Still-open decision:** whether to move `PROBLEM.md`/`AGENTS.md`/`WORKFLOW.md`/`MANIFEST.md`/
  `specs/` from `docs/` to repo root, so root `CLAUDE.md` is auto-loaded by Claude Code each
  session (currently it isn't, since it lives under `docs/`). Not yet actioned — ask before doing it.

## Merge log (most recent first)
### 2026-08-07 — `feat/initial-docs-and-specs` → `main`
Initial import of the AutoQuote planning docs (problem brief, architecture, workflow, slice specs,
diagrams). No code. Landed directly on `main` (branch and `main` were pushed at the same commit, so
no reviewable PR diff was possible).
