# PROBLEM.md — AutoQuote

The problem brief. **Read this before AGENTS.md.** AGENTS.md says *how* we build; this says *why*
and *for whom*. When a slice decision is ambiguous, the test is: does it serve the problem below?

> **Dual purpose (stated honestly).** AutoQuote is two things at once, and both are legitimate:
> 1. A real product addressing a real gap for independent service providers.
> 2. A deliberate learning vehicle for AWS, Terraform, and event-driven architecture — and a
>    concrete interview narrative (esp. the Hargreaves Lansdown pricing-engine squad: an
>    event-driven pricing pipeline I designed, built, and can narrate the trade-offs on).
>
> These pull in opposite directions (a learning build over-engineers on purpose; a product build
> ships lean). Where they conflict, the learning goal wins on infrastructure choices and the
> product goal wins on scope. Naming this keeps decisions honest instead of accidental.

---

## The problem

Independent service providers who **quote work before they do it** live in a two-document world:
an **estimate** to win the job, then one or more **invoices** to get paid. The tools that serve
them are either heavyweight accounting suites (overkill, built for bookkeepers) or lightweight
mobile invoicing apps that are simple but rigid, and — critically — treat estimating as an
afterthought.

Two specific pains:

1. **Producing an accurate estimate is slow and manual.** The provider eyeballs a job, mentally
   prices labour + materials, and types line items by hand, every time — even for jobs very
   similar to ones they've quoted before. Their pricing knowledge lives in their head and gets
   re-derived on every quote.
2. **The existing lightweight tools are frustrating in the details** — broken signature flows,
   rigid units, no integrations, opaque payment fees — and they blur estimates and invoices
   together rather than respecting that they're different documents with different rules.

## Who has it

**Primary anchor: independent service providers broadly** — freelancers, consultants, and
small service businesses who quote-then-invoice. The common shape is: 1 to ~5 people, the person
quoting is often the person doing the work, quoting from a phone or laptop between jobs, no
dedicated finance function.

**Beachhead: trades** (electricians, plumbers, decorators, landscapers, handymen). Not because the
product is trades-only, but because that's where the evidence is strongest (see below) and where
photo-based estimation has the clearest fit. Trades are the wedge; the broader freelancer/service
market is the expansion.

## Evidence (and its limits)

Signal so far comes from **InvoiceFly's own public app-store reviews** — a trades-focused
competitor with 125k+ users. Recurring, specific complaints:
- Signature flow is broken (prompts before the client can review; signatures wiped on any edit).
- Rigid quantity units (no Sq.Ft, cubic ft, linear m, etc.).
- No API, no integrations.
- Payment processing fees seen as high.
- Feels limited as a business grows (weak reporting, thin customisation).

**Honest limit:** this is inferred demand from competitor reviews, not primary research. No
AutoQuote user interviews have happened yet. That's a legitimate *starting* signal, not
validation. For the learning goal this is fine; if AutoQuote becomes a serious product, talking to
real providers is the first thing that should happen — and could invalidate assumptions here.

## The wedge — what we do differently

1. **AI auto-estimation from photos + a trained rate card.** The provider sets an explicit rate
   card and a handful of past jobs once; then a new job (photos + a line of description) drafts
   itself. AI extracts scope; the rate card does the pricing arithmetic deterministically (so the
   price is trustworthy, not hallucinated). This is the core differentiator.
2. **Estimates and invoices treated as genuinely separate documents** — correct lifecycles,
   staged invoicing (one estimate → many invoices), immutable issued invoices, sequential
   numbering. Most lightweight tools get this wrong.
3. **A fixed signature flow** — review first, sign deliberately, non-price edits don't invalidate.
4. **API-first** — the integration surface competitors don't have.

## What success looks like

- **Product:** a provider can go from "photo of a job" to a sent, signed estimate and a paid
  invoice, faster and with less manual typing than any current lightweight tool — and never hit the
  signature/units/integration walls that drive InvoiceFly's reviews.
- **Learning/career:** I can stand up and tear down an event-driven AWS system on Terraform, and
  narrate — with real trade-offs — why EventBridge/SQS/Step Functions sit where they do. The
  build doubles as the interview story.

## Non-goals (deliberately not building)

- Full accounting / bookkeeping (we export to Xero; we are not Xero).
- Payroll, inventory, CRM, job scheduling — not an all-in-one field-service suite.
- Multi-currency / complex tax engines at MVP (VAT decision still open — see AGENTS.md).
- Consumer-facing marketplace — this is a tool for the provider, not a lead-gen platform.
- Offline-first at MVP (real for trades in the field, but deferred until after native ships).

## Key risks & assumptions

- **Trust in an AI-generated price.** Mitigation: the rate card does the math deterministically;
  AI only extracts scope, and the human approves every estimate before it sends.
- **Photo-to-scope accuracy** varies wildly by trade. Assumption: "AI draft the provider edits" is
  valuable even when imperfect, because editing a draft beats typing from scratch. Unvalidated.
- **Inferred-demand risk** (above): built on competitor reviews, not user research.
- **Over-engineering risk:** the architecture is heavier than the business needs. Accepted, because
  the learning goal is explicit — but it's a cost to name, not hide.
