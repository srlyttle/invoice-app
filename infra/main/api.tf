# Hello-world Lambda + HTTP API + Cognito JWT authorizer. No VPC config on
# this Lambda: it doesn't touch RDS, and a VPC-attached Lambda would need a
# NAT gateway or VPC endpoints just to reach CloudWatch Logs/X-Ray — not
# worth it for a health check. Lambdas that need the DB (Slice 1+) attach
# to aws_subnet.private / aws_security_group.lambda then.
#
# Runs `npm run build` in services/api/health locally first — Terraform
# zips the already-built dist/, it doesn't orchestrate the build itself.

data "archive_file" "health" {
  type        = "zip"
  source_dir  = "${path.module}/../../services/api/health/dist"
  output_path = "${path.module}/.build/health.zip"
}

resource "aws_cloudwatch_log_group" "health_lambda" {
  name              = "/aws/lambda/autoquote-health"
  retention_in_days = 7
}

resource "aws_iam_role" "health_lambda" {
  name = "autoquote-health-lambda"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "health_lambda_logs" {
  role       = aws_iam_role.health_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "health_lambda_xray" {
  role       = aws_iam_role.health_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess"
}

resource "aws_lambda_function" "health" {
  function_name = "autoquote-health"
  role          = aws_iam_role.health_lambda.arn
  handler       = "index.handler"
  runtime       = "nodejs20.x"
  timeout       = 10
  memory_size   = 128

  filename         = data.archive_file.health.output_path
  source_code_hash = data.archive_file.health.output_base64sha256

  tracing_config {
    mode = "Active"
  }

  depends_on = [aws_cloudwatch_log_group.health_lambda]

  tags = {
    Name = "autoquote-health"
  }
}

resource "aws_apigatewayv2_api" "main" {
  name          = "autoquote"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = ["http://localhost:5173", "https://${aws_cloudfront_distribution.main.domain_name}"]
    allow_methods = ["GET"]
    allow_headers = ["authorization", "content-type"]
    max_age       = 300
  }
}

resource "aws_apigatewayv2_authorizer" "cognito" {
  api_id           = aws_apigatewayv2_api.main.id
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  name             = "cognito"

  jwt_configuration {
    audience = [aws_cognito_user_pool_client.web.id]
    issuer   = "https://cognito-idp.${var.region}.amazonaws.com/${aws_cognito_user_pool.main.id}"
  }
}

resource "aws_apigatewayv2_integration" "health" {
  api_id                 = aws_apigatewayv2_api.main.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.health.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "health" {
  api_id    = aws_apigatewayv2_api.main.id
  route_key = "GET /health"
  target    = "integrations/${aws_apigatewayv2_integration.health.id}"

  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito.id
}

resource "aws_lambda_permission" "apigw_health" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.health.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.main.execution_arn}/*/*/health"
}

resource "aws_cloudwatch_log_group" "api_access" {
  name              = "/aws/apigateway/autoquote"
  retention_in_days = 7
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.main.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_access.arn
    format = jsonencode({
      requestId               = "$context.requestId"
      ip                      = "$context.identity.sourceIp"
      requestTime             = "$context.requestTime"
      httpMethod              = "$context.httpMethod"
      routeKey                = "$context.routeKey"
      status                  = "$context.status"
      integrationErrorMessage = "$context.integrationErrorMessage"
    })
  }

  # No default_route_settings.logging_level: HTTP APIs (protocol_type =
  # "HTTP") don't support execution/detailed logs at all — that's a REST
  # API (v1) only feature. AWS rejects it outright; Terraform's apply just
  # silently no-ops instead of erroring, which is easy to mistake for IAM
  # propagation lag. Access logs above are the CloudWatch story here.
  # Both throttling limits set explicitly: if omitted, the AWS provider
  # sends 0 instead of leaving them unset, and API Gateway takes 0 literally
  # as zero-requests-per-second — a real outage, not a no-op. Learned this
  # the hard way debugging a 429/503 loop against a dev endpoint with a
  # handful of manual requests.
  default_route_settings {
    detailed_metrics_enabled = true
    throttling_burst_limit   = 50
    throttling_rate_limit    = 100
  }
}

output "api_endpoint" {
  value = aws_apigatewayv2_stage.default.invoke_url
}
