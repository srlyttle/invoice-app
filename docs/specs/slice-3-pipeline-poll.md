# Slice 3 — Step Functions pricing pipeline + web polling

**Goal:** orchestrate the bounded estimate pipeline and close the async loop for web via polling.
This is the slice that makes the auto-estimate feature real.

## In scope
- **Step Functions** state machine: `extract → price → draft`, triggered off `estimate.requested`
  (rule → SF, replacing the standalone extraction Lambda from Slice 2). Retries + catch per state.
  - `extract` state: Bedrock vision (reuse Slice 2 logic).
  - `price` state: **pricing** Lambda — applies the user's rate card deterministically, RAG over
    their past jobs for reference, produces line items + total.
  - `draft` state: persist draft line items, set status `drafted`, emit **`estimate.drafted`**.
- Web: after submitting a request, **poll `GET /estimates/:id`** until status = `drafted`
  (with a sensible interval + timeout + failed-state handling); render draft line items for
  review/edit.
- Human-in-loop: `POST /estimates/:id/approve` → status `approved`, emit `estimate.approved`.
  **No auto-send.**

## Out of scope
- Signatures, invoices, webhooks. Push notifications / WebSockets (Slice 6).

## Completion criteria
- [ ] `estimate.requested` drives the Step Functions pipeline to a persisted draft.
- [ ] Rate card arithmetic is deterministic and correct; AI output never overrides rate-card math.
- [ ] Web polling transitions the UI from "processing" to the draft review screen.
- [ ] User can edit and approve the draft; `estimate.approved` fires.
- [ ] A failing pipeline state is caught, surfaced as estimate status `failed`, and retryable;
      the SPA shows the failure rather than polling forever.
- [ ] Step Functions execution visible with per-state timing in X-Ray/console.
