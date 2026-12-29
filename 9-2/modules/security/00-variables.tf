variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "vpc_id" {
  description = "VPC the security groups belong to"
  type        = string
}

variable "enable_https" {
  description = "Open 443 on the ALB"
  type        = bool
  default     = false
}

variable "enable_instance_connect" {
  description = "Create the free EC2 Instance Connect Endpoint"
  type        = bool
  default     = true
}

variable "eice_subnet_id" {
  description = "Private subnet for the Instance Connect Endpoint"
  type        = string
}
