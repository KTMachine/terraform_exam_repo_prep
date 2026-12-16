output "vpc_id" {
  description = "ID of the lifecycle VPC"
  value       = aws_vpc.lab.id
}

output "security_group_id" {
  description = "Changes every time the security group is replaced"
  value       = aws_security_group.web.id
  precondition {
    condition     = length(aws_security_group.web.ingress) > 0
    error_message = "The web security group must have at least one ingress rule"
  }
}

output "app_config_version" {
  description = "SSM version of the app config parameter (resets to 1 on replacement)"
  value       = aws_ssm_parameter.app_config.version
}