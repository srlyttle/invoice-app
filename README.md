# AutoQuote

Event-driven, AWS-native estimating + invoicing platform for trades and freelancers. Also a
deliberate AWS/Terraform/event-driven learning vehicle — see `docs/AGENTS.md` for the full
architecture and `docs/WORKFLOW.md` for how this repo gets built, one slice at a time.

Start here: [`HANDOVER.md`](./HANDOVER.md) for current state, [`docs/AGENTS.md`](./docs/AGENTS.md)
for architecture.

## Prerequisites

- Terraform >= 1.15
- AWS CLI v2, authenticated (`aws sts get-caller-identity` should work)
- Node 20+

## Infra: apply from zero

The Terraform state backend (S3 + DynamoDB) is bootstrapped once, by hand, outside the normal
state — it can't depend on the backend it creates.

```bash
cd infra/bootstrap
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

Then the main infrastructure (VPC, Cognito, RDS, S3/CloudFront, EventBridge, API Gateway + Lambda):

```bash
cd infra/main
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

Teardown, in reverse order:

```bash
cd infra/main && terraform destroy
cd infra/bootstrap && terraform destroy   # only if you want to tear down the state backend itself
```

## Web SPA: build/deploy from zero

The SPA needs live values from `infra/main`'s outputs (Cognito domain, client ID, API endpoint,
CloudFront domain) — these get fresh random IDs on every `destroy`/reapply, so they're generated,
never hardcoded or committed.

```bash
# 1. Regenerate web/.env* from live Terraform outputs (run after any infra/main apply)
./scripts/generate-web-env.sh

# 2. Install deps (first time only)
cd web && npm install && cd ..

# 3. Build, sync to S3, invalidate CloudFront
./scripts/deploy-web.sh
```

For local dev instead of a deployed build:

```bash
cd web
npm run dev   # uses .env + .env.development (Cognito redirect = http://localhost:5173/callback)
```

## Lambda source

`services/api/health` is built separately from Terraform — Terraform only zips the already-built
output:

```bash
cd services/api/health
npm install
npm run build   # esbuild bundles src/index.ts -> dist/index.js
```

Run this before `terraform apply` in `infra/main` if the Lambda source changed.
