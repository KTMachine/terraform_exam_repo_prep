# Variables 

# inside this variable, validation block was added

variable "vpc_cidr" {
  description = "CIDR block for the lifecycle VPC"
  type        = string
  default     = "172.20.0.0/16"
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && endswith(var.vpc_cidr, "/16")
    error_message = "vpc_cidr must be a valid /16 CIDR block, such as 172.20.0.0/16 "
  }
}

# Security Group description

variable "sg_description" {
  description = "Security Group description. Changing it forces a new security group"
  type        = string
  default     = "Web traffic v2"
}

# Config version

# Inside this variable, validation block was added

variable "config_version" {
  description = "Bump this to force the app config parameter to be replaced"
  type        = string
  default     = "v2"
  validation {
    condition     = can(regex("^v[0-9]+$", var.config_version))
    error_message = "config_version must look like v1, v2, v3."
  }
}

# Subnet Availability Zone
variable "subnet_az" {
  description = "Availability zone for the lab subnet"
  type        = string
  default     = "us-east-1a"
}