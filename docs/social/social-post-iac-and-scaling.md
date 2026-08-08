# Social post — the infrastructure actually exists now

Ready to paste into LinkedIn (plain text — no markdown symbols in the post body). Tweak the voice
to taste. Alt hooks and optional hashtags below the main post.

---

## Main post

Last session was all planning. This one, I actually flipped the switch on AWS.

AutoQuote now has a real, running foundation: a private network (a VPC, AWS's term for your own
isolated slice of network), a login system through AWS Cognito, a database, a place to store
files, and a small serverless function sitting behind an API — all defined in code (Terraform),
not clicked together by hand in a console.

That last part matters more than it sounds. Everything was written as code specifically so I could
delete the entire thing and rebuild it from nothing, byte for byte, on demand. So that's exactly
what I did. Full teardown. Then rebuilt it from zero. If it wasn't truly reproducible, that second
build would have failed, or come back different. It didn't. Same infrastructure, twice, from a
text file.

Two honest moments worth sharing, because the real version of this work is never a straight line:

The database was originally going to be Aurora Serverless — a database that scales itself up and
down automatically with demand, so you're not paying for idle capacity. My AWS account's free-tier
guardrails blocked it outright. Rather than fight the account for an hour, I swapped to a standard,
fixed-size database and wrote down exactly why, so it's a deliberate, documented decision and not
something I'll forget I did.

Then I broke it on purpose. I deliberately removed the one permission that lets the API gateway
(the front door for requests) call the function behind it, and watched it fail — the right way, in
the logs, with a clear reason, not a mystery. Then I fixed it. Knowing how a system fails, on
purpose, before it fails on you for real, is half of what makes infrastructure trustworthy.

Once it was all up, I ran myself through a mock interview question against what I'd just built:
"a big customer just brought you 10x the traffic, sustained. What breaks first, and how do you fix
it?" Turns out the honest answer is that a database only has so many "conversations" it can hold
open at once. Enough new users at the same time, and it simply runs out — not because it's slow,
because every seat is taken. The fix is a mix of things: a proxy that shares connections more
efficiently, moving to hardware that doesn't run out of steam under sustained load, keeping a live
backup copy in a second location so a single failure doesn't take you down, and eventually a
second read-only copy of the database to spread the load. Every one of those is a real lever in
AWS, and now I know which one to pull first, and what it costs to be wrong about the order.

None of this is flashy. It's the unglamorous, plumbing-first work that makes everything built on
top of it actually trustworthy later.

---

## Alternative opening hooks (swap in for line 1)

- "I deleted my entire AWS setup on purpose today. Then I built it all back."
- "The plan said Aurora Serverless. AWS's free tier said no. Here's what I actually shipped."
- "I broke my own infrastructure on purpose today, so it wouldn't break on someone else's watch."

---

## Optional hashtags (pick a few, don't stack them all)

#buildinpublic #softwareengineering #aws #terraform #infrastructureascode #systemdesign #cloudcomputing

---

## Notes for you
- Kept AWS service names in (VPC, Cognito, Terraform, Aurora Serverless, API Gateway) for
  credibility/searchability, but every term gets a plain-English gloss in the same sentence — no
  term is left to stand alone for a non-technical reader.
- The "broke it on purpose" and "Aurora got blocked, swapped to plan B" beats are the most human,
  least-polished parts — deliberately kept in, since they're what made the first post land (real
  process over highlight reel).
- If you want a visual: a before/after Terraform `apply` output (resource count going 0 → 35 → 0 →
  35) is a striking, easy screenshot that proves the "delete it all, rebuild it all" claim without
  needing a diagram.
