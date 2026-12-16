terraform {
  required_version = "~> 1.17.1" # match your installed version
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project    = "terraform-exam-prep"
      Managed_By = "Terraform"
      Lab        = "lifecycle"
    }
  }
}