# This will hold prevent_destroy and the first ignore_changes:

# prevent_destroy: any plan that would destroy this VPC fails
resource "aws_vpc" "lab" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "lifecycle-vpc"
  }

  lifecycle {
    prevent_destroy = true
    postcondition {
      condition     = self.enable_dns_hostnames
      error_message = "DNS hostnames must be enabled to the lab VPC"
    }
  }
}

# ignore_changes: Terraform stops managing the Owner tag after creation
resource "aws_subnet" "lab" {
  vpc_id            = aws_vpc.lab.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, 1)
  availability_zone = var.subnet_az

  tags = {
    Name  = "lifecycle-subnet"
    Owner = "kareem"
  }

  lifecycle {
    ignore_changes = [tags["Owner"]]
    precondition {
      condition     = contains(data.aws_availability_zones.available.names, var.subnet_az)
      error_message = "subnet_az must be one of the available zones in this region"
    }
  }
}