# AutoQuote — file manifest

Everything created in the planning chat, in the order you'd use it. Drop this whole set into a new
repo (rename `CLAUDE.global.md` → `~/.claude/CLAUDE.md`).

## Read first — the why
- `PROBLEM.md`        → the problem, the user, the wedge, non-goals, risks. Read before AGENTS.md.

## Config (read at every Claude Code session)
- `HANDOVER.md`       → repo root — current state, updated on every merge to `main` (see the
                        `handover` skill under `.claude/skills/`). Read this first.
- `CLAUDE.global.md`  → rename to `~/.claude/CLAUDE.md` (personal prefs, all repos)
- `CLAUDE.md`         → repo root — operating manual, points at PROBLEM.md + AGENTS.md
- `WORKFLOW.md`       → repo root — the build + learning loop + kickoff prompt

## Architecture source-of-truth
- `AGENTS.md`         → architecture, data model (estimates vs invoices), events, conventions

## Diagrams
- `architecture-hla.svg`  → logical request flow (web MVP lifecycle + signed fan-out)
- `system-design.svg`     → AWS infrastructure/deployment topology (VPC, trust boundaries)
- `erd.svg`               → data model: estimates & invoices as separate sibling entities

## Slice specs (the tickets — one per session)
- `specs/slice-0-foundation.md`      → Terraform foundation + web shell on Cognito/CloudFront
- `specs/slice-1-crud.md`            → sync CRUD, estimates + invoices as separate entities
- `specs/slice-2-photos-events.md`   → photo upload, presigned S3, first event + extraction
- `specs/slice-3-pipeline-poll.md`   → Step Functions pricing pipeline + web polling
- `specs/slice-4-signature-fanout.md`→ fixed signature flow + fan-out (marks invoiceable)
- `specs/slice-5-invoicing-api.md`   → invoice domain + public API + webhooks + Stripe  (MVP done)
- `specs/slice-6-native.md`          → native app: capture, push, native signature (post-MVP)

## Suggested repo layout once you scaffold
```
repo/
  HANDOVER.md  PROBLEM.md  CLAUDE.md  AGENTS.md  WORKFLOW.md  MANIFEST.md
  .claude/skills/handover/SKILL.md
  docs/       architecture-hla.svg  system-design.svg  erd.svg
  specs/      slice-0..6.md
  infra/      services/  web/  packages/   (app/ added in slice 6)
```

## Reading order for a fresh session
HANDOVER.md → PROBLEM.md → AGENTS.md → WORKFLOW.md → the one current slice spec.
