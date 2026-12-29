variable "name" {
  description = "Prefix for resource names (also the ALB name)"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  description = "Subnets the ALB spans (at least two AZs)"
  type        = list(string)
}

variable "alb_sg_id" {
  description = "Security group for the ALB"
  type        = string
}

variable "domain_name" {
  description = "Apex domain with a Route 53 zone. Empty = HTTP only"
  type        = string
  default     = ""
}

variable "subdomain" {
  type    = string
  default = "app"
}
