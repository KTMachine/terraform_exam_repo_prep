output "dns_name" {
  value = aws_lb.this.dns_name
}

output "target_group_arn" {
  value = aws_lb_target_group.app.arn
}

output "app_url" {
  value = local.use_https ? "https://${local.app_fqdn}" : "http://${aws_lb.this.dns_name}"
}
