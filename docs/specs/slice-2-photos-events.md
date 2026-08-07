# Slice 2 — Photo upload, presigned S3, first event + extraction

**Goal:** introduce the event backbone and the photo path. First real async work.

## In scope
- `POST /uploads/presign` → returns presigned S3 PUT URL(s) + object keys.
- Web: file input / drag-drop → presigned PUT direct to S3 → `POST /estimates/:id/photos`
  registering the keys.
- `POST /estimates/:id/request` → api writes status `requested`, emits **`estimate.requested`**
  to EventBridge with photo keys + description.
- EventBridge rule → **SQS** queue (+ **DLQ**) → **extraction** Lambda.
- `extraction`: pulls photos from S3, calls **Bedrock** vision, writes extracted scope attributes
  to the estimate, emits **`job.attributes.extracted`** (consumer is a stub log for now).
- Correlation ID propagated request → event → SQS → Lambda. X-Ray across the hop.

## Out of scope
- Pricing logic, Step Functions (extraction is a single Lambda off SQS for now). Web polls
  `GET /estimates/:id` to see extracted attributes.

## Completion criteria
- [ ] Web app uploads photos direct to S3 via presigned URL; app never receives AWS creds.
- [ ] `estimate.requested` lands on the bus and drives extraction via SQS.
- [ ] Extracted attributes visible on the estimate via API within a bounded time; SPA shows them.
- [ ] Forced extraction failure lands the message in the DLQ (not lost).
- [ ] Correlation ID traceable from the originating request through to the extraction log.
