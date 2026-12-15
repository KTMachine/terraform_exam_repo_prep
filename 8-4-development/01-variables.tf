variable "vpc_cidr" {
  description = "CIDR block for the development VPC"
  type        = string
  default     = "172.16.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the development subnet"
  type        = string
  default     = "172.16.1.0/24"
}