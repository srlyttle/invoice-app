#!/usr/bin/env bash
# Regenerates web/.env* from live Terraform outputs. Needed because the API
# endpoint, Cognito domain, and CloudFront domain all get fresh random IDs
# every time infra/main is destroyed and reapplied — none of this can be
# safely hardcoded or committed.
set -euo pipefail

cd "$(dirname "$0")/../infra/main"

api_endpoint=$(terraform output -raw api_endpoint | sed 's:/*$::')
cognito_domain=$(terraform output -raw cognito_domain)
cognito_client_id=$(terraform output -raw cognito_web_client_id)
cloudfront_domain=$(terraform output -raw cloudfront_domain)

web_dir="../../web"

cat >"$web_dir/.env" <<EOF
VITE_COGNITO_DOMAIN=$cognito_domain
VITE_COGNITO_CLIENT_ID=$cognito_client_id
VITE_API_ENDPOINT=$api_endpoint
EOF

cat >"$web_dir/.env.development" <<EOF
VITE_REDIRECT_URI=http://localhost:5173/callback
EOF

cat >"$web_dir/.env.production" <<EOF
VITE_REDIRECT_URI=https://$cloudfront_domain/callback
EOF

echo "Wrote web/.env, web/.env.development, web/.env.production"
