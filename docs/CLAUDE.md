# CLAUDE.md — AutoQuote (project)

Operating manual for Claude Code in this repo. Personal prefs come from the global CLAUDE.md;
this layers project rules on top. **The architecture source-of-truth is `AGENTS.md` — do not
duplicate it here; read it.**

## Start of every session — read these first
0. `HANDOVER.md` (repo root) — current state: what's merged, what's in progress, what's next. Read
   this *first*, before anything below — it's the fastest way back into context.
1. `PROBLEM.md` — what we're solving and for whom. The *why*. Ambiguous decisions get tested against it.
2. `AGENTS.md` — architecture, data model, events, conventions. Settled context; don't relitigate.
3. `WORKFLOW.md` — the build + learning loop this repo runs on.
4. The **one** slice spec in `specs/` we are currently working on. Ignore later slices.

If I haven't named a slice, ask which one — don't guess and don't start.

## This is a learn-as-I-go build
The point is for me to understand both the code and the infrastructure at each stage, not to ship
fast. Optimise for my comprehension, not your throughput.

- **One slice per session.** Do not build ahead into later slices, even if it's trivial for you.
- **Plan before code.** For each slice, explain what you'll do and why, then STOP and wait. I'll
  interrogate the plan before you write anything.
- **Build in small, inspectable steps** — especially infra. Never `terraform apply` a large plan in
  one go; go resource-group by group so I can read each `terraform plan` and see it in the console.
- **Explain-back checkpoints.** After a working chunk, walk me through what was created and how it
  connects, then let me explain it back and correct me.
- **Stop at the slice's completion criteria.** Treat each criterion as something I must be able to
  *explain*, not just observe passing. Don't mark a slice done if I can't explain a criterion.
- **End each slice:** demonstrate the happy path, then `terraform destroy` and confirm clean teardown.
- **Then run the interview drill** (WORKFLOW.md step 10) — a timed-feeling coding + AWS system-design
  mock interview on what was just built, before moving to the next slice.

## Hard rules
- Terraform only for infra — no console-clicked resources, no drift.
- Estimates and invoices are **separate entities** (see AGENTS.md §1). Never merge them or share a
  line-item table.
- `estimate.signed` marks an estimate invoiceable; it must **not** create an invoice.
- TypeScript everywhere; shared types in `packages/`, imported by producers and consumers.
- Don't add AWS services or dependencies not in the current slice's scope without asking.
- Cost hygiene: nothing should be left running that a `terraform destroy` won't remove.
- Git: branch per slice/feature, never commit without showing the diff and getting a go-ahead first.
- **Every time a branch merges into `main`, update `HANDOVER.md`** (current state + merge log +
  next up) before starting new work. Use the `handover` skill for this.

## When I'm stuck
Prefer showing me where to look (a `terraform plan` diff, a CloudWatch log group, the Step Functions
console) over just handing me the fix. I learn the system by seeing its failure modes.
