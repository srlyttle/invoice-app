# Slice 5 — Invoice domain + public API + webhooks + Stripe Connect  (MVP complete)

**Goal:** build the real invoice lifecycle (distinct from estimates), the integration surface
InvoiceFly lacks, and payments. This completes the web MVP.

## Invoice domain (the core of this slice)
- `invoicing` service.
- **Create invoice two ways:**
  1. standalone (no estimate) — already possible from Slice 1, now issue-able.
  2. **draw-down from a signed estimate** — copy selected/prorated line items as a **snapshot**
     (`copy-on-generate`; editing the estimate afterwards never mutates the invoice). Supports
     partial invoices (deposit / progress / final), so one estimate → many invoices.
- **Sequential, gapless `invoice_number`** allocated transactionally per legal entity (reserved
  sequence — not a UUID, not a naive max+1). Only allocated at **issue**, not at draft.
- `POST /invoices/:id/issue` → status `issued`, freeze the invoice, emit **`invoice.issued`**.
  Issued invoices are immutable; corrections are new documents (credit note — stub/backlog).
- Overdue handling: scheduler flips `issued`→`overdue` past `due_at`, emits `invoice.overdue`.

## Integration surface
- **Public REST API** (clients, estimates, invoices as separate resources) with API-key auth,
  separate from the Cognito web surface. Rate limiting. **OpenAPI** published.
- **Outbound webhooks** (real dispatch): `estimate.signed`, `estimate.approved`, `invoice.issued`,
  `invoice.paid`. HMAC-signed, retry with backoff, delivery log.
- **Stripe Connect** — payment against an **invoice** (not an estimate): connect onboarding,
  payment link on issued invoice, Stripe webhook → emit `invoice.paid` / `invoice.part_paid`
  → fan-out.
- **Xero export** — one-way export of issued invoices to a sandbox org.

## Out of scope
- Native app, push, WebSocket (Slice 6). Credit notes, QuickBooks, Zapier (backlog).

## Completion criteria
- [ ] An invoice can be created standalone AND drawn down from a signed estimate as a line-item
      snapshot; editing the estimate afterwards does not change the invoice.
- [ ] One signed estimate can spawn multiple invoices (deposit + final) that sum correctly.
- [ ] `invoice_number` is sequential and gapless under concurrent issue (tested with parallel calls).
- [ ] Issued invoices are immutable; attempts to edit are rejected.
- [ ] Third party can CRUD via API key per the OpenAPI; webhooks deliver HMAC-signed, retry on fail.
- [ ] Stripe: an issued invoice can be paid; `invoice.paid` fires and fans out.
- [ ] Xero export produces a valid invoice in a sandbox org.
- [ ] **MVP acceptance:** onboard → rate card → photo request → AI estimate draft (polled) →
      approve → sign → raise invoice(s) → issue → pay.
