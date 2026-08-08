# No NAT gateway / internet gateway in this slice: nothing in the VPC needs
# outbound internet access yet. The health-check Lambda talks to API Gateway
# over the AWS backbone (not through the VPC), and RDS is only reached from
# inside the VPC. Revisit when a later slice needs Bedrock/outbound HTTP from
# inside the VPC (extraction service, Slice 3) — that'll need a NAT gateway or
# VPC endpoints.

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "autoquote-vpc"
  }
}

resource "aws_subnet" "private" {
  count = 2

  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "autoquote-private-${count.index}"
  }
}

resource "aws_security_group" "lambda" {
  name        = "autoquote-lambda"
  description = "Security group for Lambdas running inside the VPC"
  vpc_id      = aws_vpc.main.id

  egress {
    description = "Allow all outbound (needed to reach RDS + AWS APIs via VPC endpoints later)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "autoquote-lambda"
  }
}

resource "aws_security_group" "rds" {
  name        = "autoquote-rds"
  description = "Security group for the Aurora Serverless v2 Postgres cluster"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Postgres from Lambda"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.lambda.id]
  }

  tags = {
    Name = "autoquote-rds"
  }
}
