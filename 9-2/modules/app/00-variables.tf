variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "app_version" {
  description = "Shown on the page; changing it rolls the instances"
  type        = string
  default     = "v1"
}

variable "app_sg_id" {
  description = "Security group for the instances"
  type        = string
}

variable "private_subnet_ids" {
  description = "Subnets the ASG launches into"
  type        = list(string)
}

variable "target_group_arn" {
  description = "ALB target group the ASG registers instances with"
  type        = string
}

variable "asg_min" {
  type    = number
  default = 2
}

variable "asg_desired" {
  type    = number
  default = 2
}

variable "asg_max" {
  type    = number
  default = 4
}

variable "cpu_target" {
  type    = number
  default = 50
}
