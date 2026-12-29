# Region variable
variable "region" {
  description = "AWS Region for this lab"
  type        = string
  default     = "us-east-1"
}

# Lab variable
variable "lab" {
  description = "Name for prefix for resources"
  type        = string
  default     = "modules"
}

# VPC CIDR
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

# Availability Zones
variable "az_count" {
  description = "The Availability Zones, duh"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "EC2 instance type for the app servers"
  type        = string
  default     = "t3.micro"
}

variable "asg_min" {
  description = "Minimum instances in the Auto Scaling Group"
  type        = number
  default     = 2
}

variable "asg_desired" {
  description = "Desired instances at launch (scaling policy adjusts it later)"
  type        = number
  default     = 2
}

variable "asg_max" {
  description = "Maximum instances the scaling policy can launch"
  type        = number
  default     = 4
}

variable "cpu_target" {
  description = "Average CPU % the target tracking policy aims for"
  type        = number
  default     = 50
}

variable "enable_nat_gateway" {
  description = "true adds one NAT gateway (about $33/month plus data) so private instances reach the whole internet. false (default) keeps them offline except S3, which is enough for dnf on Amazon Linux 2023."
  type        = bool
  default     = false
}

variable "app_version" {
  description = "Shown on the page. Change it and apply to watch an instance refresh roll new servers."
  type        = string
  default     = "v1"
}

variable "domain_name" {
  description = "Apex domain with a Route 53 hosted zone in this account, e.g. ktmachine.org. Empty = HTTP only on the ALB's DNS name."
  type        = string
  default     = ""
}

variable "subdomain" {
  description = "Record created under domain_name for the app, e.g. app -> app.ktmachine.org"
  type        = string
  default     = "app"
}

locals {
  azs             = slice(data.aws_availability_zones.available.names, 0, var.az_count)
  public_subnets  = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, 8, i) }      # 10.20.0.0/24, 10.20.1.0/24
  private_subnets = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, 8, i + 10) } # 10.20.10.0/24, 10.20.11.0/24

  use_https = var.domain_name != ""
  app_fqdn  = local.use_https ? "${var.subdomain}.${var.domain_name}" : ""
}

variable "enable_instance_connect" {
  description = "Create a free EC2 Instance Connect Endpoint so you can SSH into the private instances without a bastion, public IP or NAT"
  type        = bool
  default     = true
}