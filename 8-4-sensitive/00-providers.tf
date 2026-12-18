terraform {
  required_version = ">= 1.11.0" # write-only arguments need 1.11+
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7" # ephemeral random_password needs 3.7+
    }
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project    = "terraform-exam-prep"
      Managed_By = "Terraform"
      Lab        = "sensitive"
    }
  }
}