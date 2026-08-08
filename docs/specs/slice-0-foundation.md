# Slice 0 — Terraform foundation + web shell

**Goal:** everything provisioned and deploying clean from zero, SPA served and authenticating.
No business logic. This is the "does the plumbing hold water" slice.

## In scope
- Terraform backend (S3 state + DynamoDB lock).
- VPC + private subnet for RDS; security groups.
- **Cognito** user pool + web app client (public/PKCE) + server app client.
- **RDS** Aurora Serverless v2 Postgres, empty, reachable from Lambda (in VPC).
- **S3** buckets: SPA assets (public via CloudFront) + photos (private). **CloudFront**
  distribution serving the SPA + fronting photos.
- **EventBridge** custom bus (no rules yet).
- One hello-world **Lambda** behind **API Gateway** HTTP API, JWT authorizer via Cognito.
- **X-Ray** + CloudWatch enabled on the Lambda + API Gateway.
- Vite React SPA shell: Cognito PKCE login, access token in memory / refresh in httpOnly cookie,
  one authed call to `GET /health` returning 200 with the user's sub. SPA deployed to S3/CloudFront.

## Out of scope
- Any estimate/invoice logic. Any events firing. Any AI. Photo upload. Native app.

## Completion criteria
- [x] `terraform apply` from empty state provisions everything; `terraform destroy` tears down clean.
- [x] SPA loads from the CloudFront URL.
- [x] Web app completes Cognito login, calls `GET /health` with a valid JWT, renders the `sub`.
- [x] Unauthenticated call to `/health` returns 401.
- [x] X-Ray trace visible for the health call end to end.
- [x] README documents `terraform apply` + SPA build/deploy from zero.

## Deviations from plan
- **RDS**: standard Postgres (`db.t4g.micro`), not Aurora Serverless v2 — this AWS account is on a
  "free plan" that rejects standard Aurora cluster creation (needs AWS's newer
  `--with-express-configuration` API path, unsupported by the Terraform AWS provider). See
  `docs/AGENTS.md` §3.3.
- **Refresh token**: kept in memory alongside the access/ID token, not an httpOnly cookie — the
  cookie approach needs a small backend (BFF) that wasn't in scope for a "no business logic" slice.
  Revisit if session persistence across page reloads becomes a real requirement.
