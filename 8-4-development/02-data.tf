# Availability zones that are up in this region
data "aws_availability_zones" "available" {
  state = "available"
}

# The region the provider is pointed at
data "aws_region" "current" {}

# The account and IAM identity running Terraform
data "aws_caller_identity" "current" {}