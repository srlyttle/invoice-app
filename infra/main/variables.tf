variable "region" {
  description = "AWS region for all AutoQuote infrastructure."
  type        = string
  default     = "eu-north-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the AutoQuote VPC."
  type        = string
  default     = "10.0.0.0/16"
}
