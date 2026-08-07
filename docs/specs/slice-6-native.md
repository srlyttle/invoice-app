# Slice 6 — Native app (post-MVP)

**Goal:** add the mobile client as a second consumer of the proven API, plus the mobile-specific
pieces deferred from the web MVP (push, native capture).

## In scope
- **Expo (React Native)** app: reuses shared TS types + the public API. Screens mirror web:
  clients, estimates, rate card, estimate request + review, signature.
- **Cognito native app client** (public/PKCE); tokens in **Expo SecureStore**.
- **Native camera capture** → presigned S3 upload (same pattern as web).
- **Push notifications:** register device push token on login (write to `devices`); `notifier`
  Lambda consumes `estimate.drafted` → **Expo Push** (→ APNs/FCM) → device deep-links to review.
  Replaces polling on mobile.
- **Native signature capture** (canvas).
- *(Optional, either client)* API Gateway **WebSocket API** for live estimate status.

## Out of scope
- Offline draft + queued upload (next backlog item). Signed-link flow can land here or stay
  backlog.

## Completion criteria
- [ ] Native app authenticates via Cognito; tokens in SecureStore.
- [ ] Native camera → presigned S3 upload works; app never receives AWS creds.
- [ ] Device receives a push on `estimate.drafted` and deep-links to the review screen.
- [ ] Native signature capture produces a valid `estimate.signed` bound to the priced snapshot.
- [ ] Feature parity with the web MVP for the core loop.

---

## Backlog (post-native, explicitly deferred)
- Offline draft + queued upload for poor field signal.
- Signed-link signature (client signs on own device).
- SNS→APNs/FCM push (replacing Expo Push) if going fully AWS-native.
- QuickBooks sync, Zapier/Make app.
- EventBridge Pipes / schema registry enforcement.
