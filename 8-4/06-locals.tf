# Locals for the TF environment
locals {
  common_tags = {
    Environment = var.environment
    Managed_By  = "Terraform"
  }
}