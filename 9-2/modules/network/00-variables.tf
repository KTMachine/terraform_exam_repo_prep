variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "region" {
  description = "Region, used for the S3 endpoint service name"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "az_count" {
  description = "How many AZs to spread subnets across"
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Add one NAT gateway (costs money hourly)"
  type        = bool
  default     = false
}
