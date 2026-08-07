# WORKFLOW.md — how we build AutoQuote

The build loop for this repo. It exists to keep a fast coding agent moving at my learning pace, so I
understand both the code and the infrastructure at each stage. Claude Code: follow this every slice.

## Ground rules
- **One slice per session.** Read `AGENTS.md` + the current slice spec only. Don't touch later slices.
- **The slice's completion criteria are comprehension checkpoints**, not just acceptance tests. A
  criterion isn't "done" when it's green — it's done when I can explain *why* it passes.
- **Nothing is done I can't explain.** A passing slice I don't understand is debt carried into every
  slice built on top of it. If I can't explain it, we stop and dig in.

## The per-slice loop

1. **Read** — Claude Code reads AGENTS.md + the one slice spec. Restate the slice's goal and its
   completion criteria back to me in one short paragraph so we're aligned on scope.

2. **Plan** — Claude Code lays out the approach: what gets built, in what order, which AWS resources
   and which code. Then STOPS. No code yet.

3. **Interrogate** — I ask why-questions and push on anything that's a black box. We adjust the plan.
   This is where most of the learning happens — don't rush it.

4. **Build in inspectable steps** — smallest useful increment at a time:
   - *Infra:* write Terraform for one resource group → `terraform plan` → I read the plan →
     `apply` → look at it in the AWS console → next group. Never one giant apply.
   - *Code:* smallest diff that advances a criterion. Explain non-obvious choices inline.

5. **Explain-back** — after a chunk works, Claude Code walks me through what was created and how the
   pieces connect. Then I explain it back in my own words; Claude Code corrects me.

6. **Demonstrate criteria** — actually run each completion criterion and show it passing. Don't
   assume — execute the happy path.

7. **Break it on purpose** — once green, deliberately break one thing (pull an IAM permission,
   malform an event, kill a Lambda) and observe how and where it fails (CloudWatch / DLQ / Step
   Functions console). Then restore. I can't debug failure modes I've never seen.

8. **Teardown** — `terraform destroy`, confirm clean, then `apply` from zero once more to prove the
   IaC is real and I understand the dependency ordering. Keeps the AWS bill near zero between sessions.

9. **Close** — if anything learned contradicts AGENTS.md, update AGENTS.md before the next slice so
   the next session inherits truth, not a stale doc. Tick the criteria. Commit (conventional commit).

## Session kickoff prompt (paste at the start of each slice)

> Read AGENTS.md, WORKFLOW.md, and specs/slice-N-*.md. Restate this slice's goal and completion
> criteria, then give me your build plan and STOP — don't write any code until I've reviewed it.
> We're doing this one slice, in small inspectable steps, learn-as-we-go per WORKFLOW.md.

## What "good" looks like at the end of a slice
- Every completion criterion passes AND I can explain each one.
- I've seen it deploy from zero and tear down clean.
- I've seen it fail at least one way and know where that failure surfaces.
- AGENTS.md reflects any decisions that changed.
