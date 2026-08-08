# AGENTS.md — AutoQuote (working name)

Event-driven, AWS-native estimating + invoicing platform for trades and freelancers, with AI
auto-estimation. Built primarily as an AWS/Terraform/event-driven learning vehicle; secondary
goal is a shippable product.

**Delivery order: web first (MVP), native mobile after MVP (Slice 6).**

> **Stated trade-off (say this in interviews before anyone else does):** this architecture is
> deliberately over-engineered for a 1–5 person trades app. A modular monolith on a Supabase/Vercel
> stack would ship faster and cost less. The event-driven AWS design is here to practise the
> patterns, not because the business demands it.

---

## 1. Estimates vs invoices — read this first

These are **two distinct documents with separate lifecycles**, not two views of one thing. Getting
this wrong corrupts the data model, so it's stated up front.

- An **estimate** is a *proposal* — "here's what the work will cost." Pre-work, revisable,
  negotiated, approved, signed. Job: win the work.
- An **invoice** is a *demand for payment* — "you owe £X by this date." A financial/legal
  instrument with a due date, payment terms, tax breakdown, and a **sequential, gapless number**.
  Job: get paid.

|  | Estimate | Invoice |
|---|---|---|
| Purpose | win the work | get paid |
| Timing | before work | during / after work |
| Binding | proposal, revisable | demand, immutable once issued |
| Numbering | internal ref, gaps fine | **sequential, no gaps** (legal/tax) |
| Mutability | edit freely until signed | **frozen once issued** — fix via credit note |
| Key fields | line items, `valid_until` | `due_at`, payment terms, tax, `invoice_number` |
| Terminal states | approved / signed / rejected / expired | paid / overdue / part-paid / written-off |
| Signature | client approval | none — it's *paid*, not agreed |

**Relationship (this is the subtle part):** estimates and invoices are **sibling top-level
entities**, NOT parent-child.
- One signed estimate → **many** invoices (deposit, progress payments, final). Trades stage-invoice.
- An invoice may exist with **no** estimate (small/repeat jobs invoiced directly).
- So `invoice.estimate_id` is a **nullable** FK. An invoice optionally references and draws down
  against an estimate but stands on its own.

**`estimate.signed` does NOT auto-create an invoice.** It marks the estimate *invoiceable* and
notifies. Invoice creation is a separate, deliberate user action ("raise deposit invoice", "raise
final invoice"). This keeps staged invoicing intact.

**Copy-on-generate:** when an invoice is generated from an estimate, its line items are a
**snapshot** — copied, never shared rows. Editing the estimate later must never mutate an issued
invoice. (Same snapshot-integrity principle as signature-vs-priced-snapshot in Slice 4.)

---

## 2. Product loop

1. **Onboarding / rate card.** Trade + explicit rate card (labour £/hr, markup %, unit rates) +
   5–10 past jobs as a pricing corpus.
2. **Auto-estimate.** Photos + description → vision extracts scope → rate card + RAG → draft
   **estimate** line items.
3. **Human-in-loop approval.** Draft shown; user edits and approves. **Never auto-sends.**
4. **Signature.** Client reviews first; signing is separate. Non-price edits don't invalidate;
   price/scope edits do. On sign, estimate becomes **invoiceable**.
5. **Invoice + payment.** User raises one or more **invoices** (standalone or drawn from the
   signed estimate) → issued with a sequential number → Stripe Connect → paid.

The rate card is load-bearing on the estimate side: AI does fuzzy scope extraction, the rate card
does the arithmetic deterministically.

---

## 3. Architecture

### 3.1 Backbone
- **EventBridge** custom bus = domain events (pub/sub, fan-out).
- **SQS** = work queues (buffer slow/retryable work). DLQ on every queue.
- **Step Functions** = the bounded estimate pipeline (extract → price → draft), orchestrated.
- Rule: **orchestrate within a bounded workflow, choreograph across domains.**

### 3.2 Services (Lambda / Node + TypeScript, Terraform)
- `api` — API Gateway (HTTP API) → Lambda. Public REST + client BFF.
- `extraction` — Bedrock vision, scope attributes from photos.
- `pricing` — rate card + RAG, writes estimate line items.
- `signature` — signature state machine + validity rules.
- `invoicing` — invoice creation, **sequential numbering**, issue, payment reconciliation.
- `notifier` — reacts to events, notifications. Web MVP minimal (client polls); push in Slice 6.
- `webhooks` — outbound webhook dispatch.

### 3.3 Data model / storage
Estimates and invoices are **separate tables**, not one document with a type flag.

- `clients` — id PK, name, email, …
- `rate_cards` — id PK, user, labour rate, markup %, unit rates
- **`estimates`** — id PK, client_id FK, status (`draft→sent→approved→signed`, + `rejected`,
  `expired`), `valid_until`, total, extracted attributes
- **`estimate_line_items`** — id PK, estimate_id FK, description, qty, unit, unit_price
- **`invoices`** — id PK, client_id FK, **estimate_id FK (nullable)**, **invoice_number
  (sequential, gapless)**, status (`draft→issued→part_paid→paid`, + `overdue`, `void`,
  `written_off`), `issued_at`, `due_at`, payment_terms, tax, total
- **`invoice_line_items`** — id PK, invoice_id FK, description, qty, unit, unit_price (snapshot)
- `devices` — push tokens (Slice 6)

**Invoice numbering** is a real constraint: sequential + gapless, per legal entity, allocated
transactionally (a reserved sequence, not a UUID or a random counter). Get it right early.

- **RDS Postgres** — private VPC subnet. Originally planned as Aurora Serverless v2; deferred to
  standard RDS (`db.t4g.micro`, Free Tier eligible) in Slice 0 because this AWS account is on a
  "free plan" that rejects standard Aurora cluster creation (AWS requires the newer
  `--with-express-configuration` API path for free-plan accounts, which the Terraform AWS provider
  doesn't yet support). Revisit Aurora Serverless v2 once the account plan is upgraded or provider
  support lands — the schema/access pattern doesn't change either way.
- **S3** — SPA assets + job photos (photos uploaded direct via presigned URLs).
- **CloudFront** — serves SPA + fronts photo delivery.

### 3.4 Auth
- **Cognito** user pool. App clients: web (public/PKCE, MVP), server (confidential), native (Slice 6).

### 3.5 AI
- **Bedrock** (Claude vision) — for the AWS reps. Extraction + pricing only. Invoices involve no AI.

### 3.6 Web client (MVP) — Vite React SPA on S3 + CloudFront
- Same public API any third party uses (API-first). *Alt: Next.js/Vercel if optimising ship-speed.*
- Photo upload: presigned S3 PUT direct.
- Async result (MVP = **polling** `GET /estimates/:id` until `drafted`). WebSocket live status
  deferred to Slice 6.
- Signature (MVP): in-person on-screen canvas. Signed-link deferred.

### 3.7 Native client (Slice 6, post-MVP) — Expo
- Native capture, Expo SecureStore, **push** (notifier → Expo Push on `estimate.drafted`), native
  signature. Offline/field mode = later backlog.

### 3.8 Observability
- **X-Ray** traces + **CloudWatch** logs/metrics from day one. Correlation IDs through all events.

---

## 4. Domain events (EventBridge)

Two clean lifecycles + one bridge.

**Estimate domain**
| Event | Emitted by | Consumers |
|---|---|---|
| `estimate.requested` | api | SQS → Step Functions |
| `job.attributes.extracted` | extraction (SF) | pricing (SF) |
| `estimate.drafted` | pricing (SF) | web: none (poll) / native: notifier |
| `estimate.approved` | api | audit |
| `estimate.sent` | api | notifier |
| `estimate.signed` | signature | **notifier + analytics + webhooks** (marks invoiceable — does NOT create an invoice) |
| `estimate.rejected` / `estimate.expired` | api / scheduler | audit |

**Invoice domain**
| Event | Emitted by | Consumers |
|---|---|---|
| `invoice.issued` | invoicing | notifier, webhooks, analytics |
| `invoice.sent` | invoicing | notifier |
| `invoice.paid` / `invoice.part_paid` | stripe handler | notifier, webhooks, analytics |
| `invoice.overdue` | scheduler | notifier |
| `invoice.voided` | invoicing | analytics, webhooks |

Versioned schemas (schema registry). Correlation ID on every event.

---

## 5. Public API + integrations (the InvoiceFly gap — they have none)
- REST: clients, **estimates**, **invoices** (separate resources) CRUD. OpenAPI-documented.
- Webhooks: `estimate.signed`, `estimate.approved`, `invoice.issued`, `invoice.paid`.
- **Stripe Connect** — against invoices (reuse Plugpatch patterns).
- Accounting export: Xero first (invoices), QuickBooks later.

---

## 6. Conventions
- TypeScript everywhere. Node 20 Lambda.
- Terraform only; state in S3 + DynamoDB lock.
- Monorepo — `infra/`, `services/`, `web/`, `app/` (Slice 6), `packages/` (shared types + event
  schemas, imported by producers and consumers).
- Testing: unit per Lambda; integration on LocalStack; one e2e happy-path per slice.
- **Done per slice:** clean `terraform apply` from zero, criteria met, happy path demonstrated,
  **`terraform destroy` works** (cost hygiene).

---

## 7. Slice sequence
- **Slice 0** — Terraform foundation + web app client on Cognito + SPA on CloudFront.
- **Slice 1** — Sync CRUD with **estimates and invoices modelled as separate sibling entities** +
  web authenticates and hits the API.
- **Slice 2** — Web photo upload → presigned S3 → `estimate.requested` → SQS → extraction.
- **Slice 3** — Step Functions pricing pipeline (Bedrock) + web polls for draft status.
- **Slice 4** — Fixed signature flow + fan-out on `estimate.signed` (marks invoiceable; **no**
  auto-invoice).
- **Slice 5** — **Invoice domain** (create/draw-down, sequential numbering, issue) + public API +
  webhooks + Stripe Connect. **← MVP complete.**
- **Slice 6 (post-MVP)** — Native app: capture, push, native signature.

See `specs/` for per-slice detail and completion criteria.
