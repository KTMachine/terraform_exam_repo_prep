# Only root outputs show in `terraform output`, so child values are re-exported here.

output "app_url" {
  description = "Open this in a browser and refresh: the instance ID and AZ should change"
  value       = module.alb.app_url
}

output "alb_dns_name" {
  description = "The ALB's public DNS name"
  value       = module.alb.dns_name
}

output "asg_name" {
  description = "For aws autoscaling CLI commands"
  value       = module.app.asg_name
}

output "target_group_arn" {
  description = "For aws elbv2 describe-target-health"
  value       = module.alb.target_group_arn
}

output "private_subnet_ids" {
  description = "Where the instances live, keyed by AZ"
  value       = module.network.private_subnet_ids
}

output "nat_gateway_enabled" {
  description = "Reminder: true means you are paying for a NAT gateway right now"
  value       = var.enable_nat_gateway
}
