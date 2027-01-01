# Provider
terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Same backend as other projects
  backend "s3" {
    bucket       = "ktsurpreme-tfstate"
    key          = "10-1/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project   = var.lab
      ManagedBy = "terraform"
    }
  }
}