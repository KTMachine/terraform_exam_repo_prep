# This holds replace_triggered_by and a second ignore_changes:

# terraform_data is built into Terraform and creates nothing in AWS.
# Its input changes whenever config_version changes.
resource "terraform_data" "config_version" {
  input = var.config_version
}

# replace_triggered_by: placed whenever config_version changes,
# even though none of this parameter's own arguments changed.
resource "aws_ssm_parameter" "app_config" {
  name  = "/lifecycle-lab/app-config"
  type  = "String"
  value = "max_connections=100"

  lifecycle {
    replace_triggered_by = [terraform_data.config_version]
  }
}

# ignore_changes on a value: someone may tune this outside Terraform
resource "aws_ssm_parameter" "feature_flag" {
  name  = "/lifecycle-lab/feature-flag"
  type  = "String"
  value = "off"

  lifecycle {
    ignore_changes = [value]
  }
}