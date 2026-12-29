output "app_url" {
  description = "Open this in a browser and refresh: the instance ID and AZ should change"
  value       = local.use_https ? "https://${local.app_fqdn}" : "http://${aws_lb.this.dns_name}"
}

output "alb_dns_name" {
  description = "The ALB's public DNS name"
  value       = aws_lb.this.dns_name
}

output "asg_name" {
  description = "For aws autoscaling CLI commands"
  value       = aws_autoscaling_group.app.name
}

output "target_group_arn" {
  description = "For aws elbv2 describe-target-health"
  value       = aws_lb_target_group.app.arn
}

output "private_subnet_ids" {
  description = "Where the instances live, keyed by AZ"
  value       = { for az, s in aws_subnet.private : az => s.id }
}

output "nat_gateway_enabled" {
  description = "Reminder: true means you are paying for a NAT gateway right now"
  value       = var.enable_nat_gateway
}
