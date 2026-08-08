terraform {
  required_version = ">= 1.15"

  backend "s3" {
    bucket         = "autoquote-tfstate-955449981632"
    key            = "main/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "autoquote-tflock"
    encrypt        = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project = "autoquote"
      Slice   = "0"
    }
  }
}
