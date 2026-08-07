# Slice 1 — Sync CRUD (estimates + invoices as separate entities) + web connection proven

**Goal:** get the domain model right and prove the web↔backend loop. Still fully synchronous.
**The important fix this slice: estimates and invoices are separate sibling tables from day one** —
not one "document" with a type flag. Retrofitting this later is expensive.

## Data model (see ERD)
- `clients` — id PK, name, email
- `rate_cards` — id PK, user, labour rate, markup %, unit rates
- `estimates` — id PK, client_id FK, status, valid_until, total
  - status enum: `draft → sent → approved → signed`, plus `rejected`, `expired`
- `estimate_line_items` — id PK, estimate_id FK, description, qty, unit, unit_price
- `invoices` — id PK, client_id FK, **estimate_id FK (nullable)**, **invoice_number**, status,
  issued_at, due_at, payment_terms, tax, total
  - status enum: `draft → issued → part_paid → paid`, plus `overdue`, `void`, `written_off`
- `invoice_line_items` — id PK, invoice_id FK, description, qty, unit, unit_price
- `devices` — empty for now (Slice 6)

Relationships: client 1—N estimates; client 1—N invoices; estimate 1—N estimate_line_items;
invoice 1—N invoice_line_items; **estimate 0..1 —N invoices** (an invoice may reference an
estimate; an estimate may be billed by many invoices, or none).

## In scope
- Migrations for all tables above.
- REST endpoints (Cognito-authed, user-scoped): `clients`, `rate_cards`, **`estimates`**,
  **`invoices`** — all CRUD, as **separate resources** (`/estimates/*` and `/invoices/*`).
  - Estimates: create draft, add/edit line items, set status.
  - Invoices: create draft (standalone), add/edit line items, set status. (Draw-down from an
    estimate + sequential numbering land in Slice 5 — here invoices are manually created.)
- Shared TS types in `packages/` (separate `Estimate` and `Invoice` types — do not union them).
- Web screens: client list/create, estimate list + detail (editable line items), invoice list +
  detail (editable line items), rate card editor.

## Out of scope
- Photos, AI, events, signatures, payments. Sequential invoice numbering + estimate→invoice
  draw-down (Slice 5).

## Completion criteria
- [ ] Estimates and invoices are distinct tables with distinct status enums; no shared line-item table.
- [ ] From the web app: create a client; create an estimate with line items; **separately** create
      an invoice with line items; both persist and reload correctly.
- [ ] `invoices.estimate_id` is nullable and a standalone invoice (no estimate) works end to end.
- [ ] All endpoints reject cross-user access.
- [ ] Shared `Estimate` / `Invoice` types compile against both `services/` and `web/`.
- [ ] One integration test each for the estimate and invoice create→edit→fetch paths.
