output "parameter_names" {
  description = "The four parameters this lab creates"
  value = [
    aws_ssm_parameter.db_password_classic.name,
    aws_ssm_parameter.random_classic.name,
    aws_ssm_parameter.db_password_wo.name,
    aws_ssm_parameter.api_token.name,
  ]
}

# Without sensitive = true, Terraform refuses to plan this output.
output "db_password" {
  description = "Shown as <sensitive> in the CLI, but saved in state"
  value       = var.db_password
  sensitive   = true
}

output "db_password_wo_version" {
  description = "SSM version of the write-only parameter. Goes up by one each time a new value is sent."
  value       = aws_ssm_parameter.db_password_wo.version
}

# output "api_token" {
#   value     = var.api_token
#   ephemeral = true
# }