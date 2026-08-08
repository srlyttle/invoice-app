# Interview prep — revision notes

Running log of the interview drills from `WORKFLOW.md` step 10, one section per slice. Written as
flashcard-style Q&A for a quick reread the day before an interview, not as a tutorial — if a
question doesn't jog the answer, go re-read the relevant code/AGENTS.md section, don't just read
the answer here and move on.

---

## Slice 0 — Terraform foundation + web shell

### Coding: PKCE code verifier / code challenge (RFC 7636)

**Prompt:** implement `generateCodeVerifier()` and `generateCodeChallenge(verifier)` from scratch —
crypto-random verifier (43–128 chars, unreserved URL-safe charset), SHA-256 + base64url challenge,
Web Crypto only, no libraries.

Reference implementation: [`web/src/auth/pkce.ts`](../web/src/auth/pkce.ts).

**What a reviewer checks for, and why each one matters:**

| Check | Why it's a real failure mode |
|---|---|
| `crypto.getRandomValues`, not `Math.random()` | `Math.random()` is not cryptographically secure — its output is predictable enough to be a real attack surface for anything security-sensitive (session tokens, verifiers, nonces). |
| Binary → base64 via `String.fromCharCode(byte)` per byte, *then* `btoa()` | Calling `btoa()` directly on arbitrary text throws on non-Latin1 input, or silently mangles bytes >127. `btoa()` expects a "binary string" (one char = one byte), not text. |
| `base64` → `base64url`: replace `+`→`-`, `/`→`_`, strip `=` padding | Standard base64 uses characters (`+`, `/`, `=`) that aren't URL-safe — they'd need percent-encoding in a query string. base64url swaps them out so the value can go straight into a URL. |
| `TextEncoder().encode(verifier)` before hashing | The challenge must be `SHA256(ASCII(verifier))` per the RFC. Since the verifier's charset is always ASCII, UTF-8 encoding introduces no mismatch — but hashing the wrong byte representation (e.g. UTF-16) is a classic way to silently produce a challenge that doesn't match what the auth server expects. |
| Verifier length lands in [43, 128] | Below 43 chars, an OAuth server should reject the request outright (spec violation, weak entropy). 32 random bytes → 43 base64url chars is *the* standard choice (it's literally RFC 7636 Appendix B's example) — the tightest byte count that still clears the minimum. |

**Follow-up 1 — why 32 bytes specifically, what changes at 16 or 96?**

- 16 bytes → ~22 base64url chars. Under the 43-char RFC minimum — a compliant auth server can and
  should reject this. Also weaker entropy for a value that's meant to prevent authorization-code
  interception.
- 32 bytes → 43 chars exactly. Smallest byte count that clears the minimum — no wasted entropy,
  no spec risk. This is why it's the standard default.
- 96 bytes → 96 is divisible by 3, so base64 needs **no padding**: 96 × 8 ÷ 6 = 128 chars exactly —
  which is the RFC's **maximum**. It's not that 96 "breaks" anything — it's the largest
  whole-byte-multiple-of-3 count that still fits under the ceiling. Go higher (say 100 bytes) and
  you exceed 128 chars and violate the spec.

**Follow-up 2 — first unit test for a function with non-deterministic output?**

You can't assert an exact value for `generateCodeVerifier()` (it's random by design), so test
invariants instead:
- **Length**: output is 43 chars (for the 32-byte implementation) — or in [43, 128] generally.
- **Charset**: matches `^[A-Za-z0-9\-_]+$` — no `+`, `/`, or `=` leaking through.
- **Non-determinism sanity check**: call it twice, assert the two outputs differ (coarse, not a
  real entropy test, but catches an accidentally-hardcoded return value).

`generateCodeChallenge()` *is* deterministic for a fixed input (SHA-256 has no randomness), so it
deserves a stronger test: assert against a known reference vector. RFC 7636 Appendix B gives one —
verifier `dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk` must produce challenge
`E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM`. Testing against the spec's own vector is stronger
proof of correctness than testing your implementation against itself.

### System design: scaling the data layer 10x

**Scenario:** a flagship customer brings a sustained (not spiky) 10x traffic increase. Current
data layer: `db.t4g.micro` Postgres, single-AZ, private subnet, reached by VPC-attached Lambdas —
i.e. exactly what Slice 0 actually built.

**What breaks first, and why:**
- **Connection exhaustion, before CPU.** `db.t4g.micro` has 1 GiB RAM; RDS's default
  `max_connections` formula (`LEAST(DBInstanceClassMemory/9531392, 5000)`) caps it around
  80–110 connections. VPC Lambdas don't pool connections across invocations by default — each
  concurrent execution environment opens its own. At 10x sustained load, Lambda concurrency climbs
  into the hundreds and connections run out in minutes. Symptom: `FATAL: sorry, too many clients
  already` in logs, Lambda invocations timing out in `pg.connect()`, 5xx to users.
- **In parallel, burst-credit exhaustion.** `t4g` is burstable — fine for spiky load (burn
  credits, recover at idle), not for *sustained* above-baseline load, which drains
  `CPUCreditBalance` to zero and then permanently throttles to baseline. Shows up as steadily
  climbing query latency rather than a spike-and-recover pattern. Hits slightly after the
  connection ceiling, doesn't self-resolve.

**Redesign, in priority order — and the pushback each step got:**

| Step | Reasoning | Interrogation raised |
|---|---|---|
| RDS Proxy in front of Postgres | Fixes the actual breaking mechanism (connection exhaustion), no app-logic change, cheapest highest-leverage fix | Is this even the first move? Lambda execution environments are reused across warm invocations — holding the `pg` client at module scope (outside the handler) reuses connections on warm starts for free, zero new infra. What does that *not* solve, that forces reaching for Proxy anyway? |
| Right-size to a fixed-performance class (`m6g`/`r6g`), not just a bigger `t4g` | Sustained load on a bigger burstable instance just hits the same credit wall later | — |
| Multi-AZ | Orthogonal to the load problem — closes the "single instance, single AZ, paying customer" durability gap | Why third, not first/parallel? It's a single Terraform attribute, no app changes, no new correctness bug class (unlike the replica) — what's the actual argument for sequencing behind Proxy rather than doing both same-day? |
| Read replica | Gate on Performance Insights read/write split, don't provision blind | Introduces a failure class that doesn't exist today: read-your-writes inconsistency (write, then a read routed to a lagging replica appears to have vanished). How do you mitigate this without losing the throughput benefit — is "route this read back to the writer" viable, and where does that logic live? |
| Cache / SQS decoupling | Only after the above, and only for confirmed hot paths | — |

**The big one:** this redesign — Proxy + right-sized compute + Multi-AZ + replica — is roughly
hand-assembling what **Aurora Serverless v2** gives you out of the box (connection multiplexing,
auto-scaling compute, built-in Multi-AZ/replicas). Slice 0 deferred Aurora specifically because of
an AWS free-plan account restriction, not because standard RDS was the better architectural call
(see `AGENTS.md` §3.3). **Open question to have a sharp answer for:** if that restriction lifted,
would you migrate to Aurora over maintaining the hand-built stack — and what would that migration
actually cost in risk/downtime once there's live customer data on the standard-RDS setup, not just
in dollars?

**Cost, ballparked (ballpark ⇒ get real numbers before presenting to a budget owner):** today
~$12–15/mo (`t4g.micro` single-AZ). Target redesign roughly $250–350/mo (Proxy ~$20–25/mo, a
sized-up fixed-performance instance ~$70–150/mo depending on size, Multi-AZ roughly doubling the
instance line, a same-size replica adding another full instance). A 15–20x cost increase against a
10x traffic increase — reasonable given it also buys availability that didn't exist before.
Cheaper intermediate step: Proxy + one size-up instance, no Multi-AZ/replica yet (~$90–120/mo) —
ships fast, fixes the actual breaking mechanism, buys real sizing data before committing further.

**Blast radius, before vs. after:** today's failure is binary and severe (instance dies → down
until manual restore, possible data loss depending on backup window). The redesign trades that one
catastrophic-but-rare mode for several smaller, mostly auto-recovering ones (Proxy connection
pinning if misconfigured degrades back toward today's exact failure; a botched Multi-AZ failover
is a bounded 30–120s blip if Lambdas retry with backoff) — plus one genuinely *new* bug class from
replica lag that has to be explicitly tested for, since with one instance there was only ever one
copy of the truth. Net blast radius is smaller, but the number of distinct things that can go
slightly wrong goes up — alarms on `DatabaseConnections`, `CPUCreditBalance`, and `ReplicaLag`
should exist before calling this done, not after.

### Culture

*Not yet run this slice.*
