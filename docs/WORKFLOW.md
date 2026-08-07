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

10. **Interview drill** — before moving to the next slice, Claude Code runs a short mock-interview
    against what was just built, mirroring the format used by fullstack/AWS contract interviews
    (coding exercise → system design → culture questions). **I write; Claude Code checks.** Claude
    Code never writes solution code or the design during the drill — only prompts, questions, and
    critiques afterward. The point is active recall, not another AI-authored artifact.
    - **Coding (~10 min equivalent):** Claude Code gives me a small exercise rooted in the slice
      (extend a function, fix a bug it seeds, improve a snippet's error handling) — I write the code
      myself, no AI assist, as if screen-sharing. Claude Code then reviews what I wrote like a bar-raiser:
      correctness, edge cases, what a senior reviewer would flag — not a rewrite.
    - **System design (~15–20 min equivalent, the weighted half):** Claude Code poses an AWS problem
      building on what this slice touched — a scaling question, a failure scenario, "redesign this
      part for 10x load / a new constraint" — Miro-board style. I describe/sketch the design in
      words; Claude Code interrogates it like an interviewer: pokes at failure modes, cost, blast
      radius, alternatives I didn't consider, and won't let a hand-wavy answer pass. This is the
      priority segment since system design is the named weak spot — give it the most time and the
      hardest pushback.
    - **Culture (~5 min, occasional):** every few slices, one process/teamwork question (e.g. "how do
      you decide when to ask vs. decide alone", "tell me about disagreeing with a tech lead").
    - Keep it interview-paced, not a re-teaching session. If I fumble, note it and move on — unless I
      ask to dig in.
    - Every few slices (roughly every 2–3), run one drill as a single timed-feeling 90-minute pass
      across a slice or two, matching the full Which?-style format end to end, for stamina under the
      real structure rather than just isolated skill practice.

## Session kickoff prompt (paste at the start of each slice)

> Read AGENTS.md, WORKFLOW.md, and specs/slice-N-*.md. Restate this slice's goal and completion
> criteria, then give me your build plan and STOP — don't write any code until I've reviewed it.
> We're doing this one slice, in small inspectable steps, learn-as-we-go per WORKFLOW.md.

## What "good" looks like at the end of a slice
- Every completion criterion passes AND I can explain each one.
- I've seen it deploy from zero and tear down clean.
- I've seen it fail at least one way and know where that failure surfaces.
- AGENTS.md reflects any decisions that changed.
- I've been drilled on the slice's AWS concepts and code, interview-style, not just walked through it.
