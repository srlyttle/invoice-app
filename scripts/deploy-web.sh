#!/usr/bin/env bash
# Builds and deploys the SPA: sync to S3, invalidate CloudFront. Run
# ./scripts/generate-web-env.sh first if infra/main has changed since the
# last deploy.
set -euo pipefail

cd "$(dirname "$0")/../infra/main"
spa_bucket=$(terraform output -raw spa_bucket)
distribution_id=$(terraform output -raw cloudfront_distribution_id)

cd ../../web
npm run build

aws s3 sync dist/ "s3://$spa_bucket" --delete
aws cloudfront create-invalidation --distribution-id "$distribution_id" --paths "/*"

echo "Deployed to https://$(terraform -chdir=../infra/main output -raw cloudfront_domain)"
