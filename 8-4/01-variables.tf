variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "environment" {
  description = "Environment name for tagging"
  type        = string
  default     = "learning-terraform"
}

variable "subnets" {
  description = "Subnets to create, keyed by name"
  type = map(object({
    cidr   = string
    public = bool
  }))
  default = {
    public  = { cidr = "10.0.1.0/24", public = true }
    private = { cidr = "10.0.2.0/24", public = false }
  }
}

# Subnet Variables
# variable "public_subnet_cidr" {
#   description = "CIDR block for public subnet"
#   type        = string
#   default     = "10.0.1.0/24"
# }

# variable "private_subnet_cidr" {
#   description = "CIDR block for private subnet"
#   type        = string
#   default     = "10.0.2.0/24"
# }

# variable "availability_zone" {
#   description = "Availability zone for subnets"
#   type        = string
#   default     = "us-east-1a"
# }