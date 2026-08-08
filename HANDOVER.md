# HANDOVER.md — AutoQuote

Living state-of-the-build doc. **Read this first** in any new session — it says where we are right
now, in one place, so picking the project back up doesn't mean re-deriving state from git log.
Updated every time a branch merges into `main` (see the `handover` skill).

## Current state
- **Slice:** Slice 0 (Terraform foundation + web shell) is **complete** — all completion criteria
  met and demonstrated live: full `terraform destroy` + reapply from zero, a deliberate
  break-it-on-purpose exercise (revoked the Lambda's API Gateway invoke permission, observed the
  500 + exact CloudWatch error, restored it), SPA login → authenticated `GET /health` call
  rendering the user's `sub`, unauthenticated call → 401, X-Ray trace visible end to end.
- **On `main`:** still just planning docs — Slice 0's work hasn't merged yet.
- **Open branch:** `slice-0-foundation`, committed
  (`feat: slice 0 - Terraform foundation + authenticated web shell`), ready for review/merge.
- **AWS infra:** currently **live** (VPC, Cognito, RDS, S3/CloudFront, EventBridge, Lambda/API
  Gateway) — reapplied after the destroy/reapply proof, per an explicit decision not to leave it
  torn down mid-session. Destroy `infra/main` before a long gap between sessions (cost hygiene);
  `infra/bootstrap` (state backend) should stay up.
- **Incident, resolved:** mid-session the Terraform state S3 bucket (`autoquote-tfstate-...`) got
  manually deleted outside of Terraform (along with unrelated old buckets, cleaned up directly in
  AWS). No live resources were lost — `infra/main` was already fully destroyed at that point.
  Recovered by recreating the bucket via `infra/bootstrap` and clearing a stale DynamoDB
  state-digest entry that was blocking re-init. If this happens again:
  `aws dynamodb scan --table-name autoquote-tflock` — look for a leftover `-md5` digest item
  pointing at a state file that no longer exists, delete just that item.

## Next up
- **Review + merge `slice-0-foundation` → `main`** — not yet done, ask before merging (branch
  isn't merged just because the work is finished).
- Interview drill for Slice 0 is done (coding: PKCE implementation from scratch; system design:
  scaling the DB 10x) — written up in `docs/INTERVIEW-PREP.md` for pre-interview revision. Culture
  question not run yet this slice (cadence is "every few slices," not every one).
- After merge: start Slice 1 (sync CRUD, estimates/invoices modelled as separate sibling entities,
  web authenticates and hits the API) — see `docs/specs/slice-1-crud.md`.
- **Deviation logged this slice:** RDS is standard Postgres (`db.t4g.micro`), not Aurora
  Serverless v2 — this AWS account's free-plan tier rejects standard Aurora cluster creation. See
  `docs/AGENTS.md` §3.3 and `docs/specs/slice-0-foundation.md`.
- **Still-open decision** (carried over, not yet actioned): whether to move
  `PROBLEM.md`/`AGENTS.md`/`WORKFLOW.md`/`MANIFEST.md`/`specs/` from `docs/` to repo root, so root
  `CLAUDE.md` is auto-loaded by Claude Code each session. Ask before doing it.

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
