output "state_bucket" {
  description = "S3 bucket holding Terraform state for infra/main. Reference this in infra/main/backend.tf."
  value       = aws_s3_bucket.tfstate.id
}

output "lock_table" {
  description = "DynamoDB table used for Terraform state locking. Reference this in infra/main/backend.tf."
  value       = aws_dynamodb_table.tflock.name
}

output "region" {
  value = var.region
}
