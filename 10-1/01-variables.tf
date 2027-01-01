# Region
variable "region" {
  description = "Self-explanatory"
  type        = string
  default     = "us-east-1"
}

# Project
variable "lab" {
  description = "Name of the lab"
  type        = string
  default     = "New Years"
}

# Environment
variable "environment" {
  description = "Environment name"
  type        = string
  default     = "testing"
}

# VPC CIDR
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "172.16.0.0/16"
}

# Subnet CIDR
variable "subnet_cidr" {
  description = "CIDR block for subnet"
  type        = string
  default     = "172.16.1.0/24"
}

# Project Name
variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
  default     = "dynamic-infrastructure"
}