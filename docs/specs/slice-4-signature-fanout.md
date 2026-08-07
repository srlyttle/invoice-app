# Slice 4 — Fixed signature flow + fan-out on signed (marks invoiceable, no auto-invoice)

**Goal:** fix InvoiceFly's worst behaviour, demonstrate EventBridge fan-out, and correctly model
that **signing an estimate does not create an invoice** — it makes the estimate invoiceable.

## The signature fix (vs InvoiceFly)
- Client **reviews the full estimate first**; signing is a separate, deliberate action.
- Editing **non-price fields** (notes, photos) does **not** invalidate a signature. Only
  **price/scope changes** invalidate it, and the user is warned first.
- Signature validity is a state machine bound to a hash of the priced snapshot.

## In scope
- `signature` service + `signatures` table (estimate_id, signer, signed_at, priced-snapshot hash).
- `POST /estimates/:id/send` → status `sent`, emit `estimate.sent`.
- Web in-person signature capture (canvas) → validate against current priced snapshot → status
  `signed`, emit **`estimate.signed`**. (Signed-link deferred to Slice 6.)
- On `estimate.signed`, set an `invoiceable` flag on the estimate.
- **Fan-out** on `estimate.signed` (three independent rules, zero coupling):
  1. `notifier` → "estimate signed" notification.
  2. analytics/audit → append-only log.
  3. webhook dispatcher stub (real dispatch in Slice 5).
- **No invoice is created here.** Invoicing is a separate deliberate action (Slice 5).

## Out of scope
- Invoice creation, numbering, Stripe, real webhooks (all Slice 5). Signed-link (Slice 6).

## Completion criteria
- [ ] Signing requires prior review; no prompt before the client can read the estimate.
- [ ] Editing notes/photos on a signed estimate keeps the signature valid; editing price/scope
      invalidates it and warns first.
- [ ] `estimate.signed` sets `invoiceable` and fans out to all three consumers independently;
      killing one consumer doesn't affect the others.
- [ ] **No `invoices` row is created as a side effect of signing** (verified — this is the fix).
- [ ] Signature is bound to the exact priced snapshot (hash mismatch = invalid).
