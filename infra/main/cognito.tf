# Callback/logout URLs cover both local dev (Vite default port) and the
# deployed SPA on CloudFront.

resource "aws_cognito_user_pool" "main" {
  name = "autoquote-users"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_uppercase = true
    require_numbers   = true
    require_symbols   = false
  }

  # MVP: no MFA. Revisit before real user data goes through this.
  mfa_configuration = "OFF"

  deletion_protection = "INACTIVE" # must stay destroyable per WORKFLOW.md cost hygiene

  tags = {
    Name = "autoquote-users"
  }
}

resource "aws_cognito_user_pool_domain" "main" {
  domain       = "autoquote-${data.aws_caller_identity.current.account_id}"
  user_pool_id = aws_cognito_user_pool.main.id
}

resource "aws_cognito_user_pool_client" "web" {
  name         = "autoquote-web"
  user_pool_id = aws_cognito_user_pool.main.id

  generate_secret = false # public client — PKCE, no secret to leak in the SPA bundle

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email", "profile"]
  supported_identity_providers         = ["COGNITO"]

  callback_urls = [
    "http://localhost:5173/callback",
    "https://${aws_cloudfront_distribution.main.domain_name}/callback",
  ]
  logout_urls = [
    "http://localhost:5173",
    "https://${aws_cloudfront_distribution.main.domain_name}",
  ]

  explicit_auth_flows = ["ALLOW_REFRESH_TOKEN_AUTH"]

  prevent_user_existence_errors = "ENABLED"

  access_token_validity  = 60 # minutes
  id_token_validity      = 60 # minutes
  refresh_token_validity = 30 # days

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }
}

resource "aws_cognito_user_pool_client" "server" {
  name         = "autoquote-server"
  user_pool_id = aws_cognito_user_pool.main.id

  generate_secret = true # confidential client — used server-side only, never shipped to a browser

  explicit_auth_flows = ["ALLOW_ADMIN_USER_PASSWORD_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]

  prevent_user_existence_errors = "ENABLED"
}
