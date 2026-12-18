# Part 3: an ephemeral resource. Terraform generates the password during each
# plan and apply and never writes it to state or to a plan file.
ephemeral "random_password" "db" {
  length  = 20
  special = false
}

# value_wo is a write-only argument: sent to AWS, never stored in state.
# Terraform can't compare a value it never stored, so value_wo_version
# tells it when to send a new one.
resource "aws_ssm_parameter" "db_password_wo" {
  name             = "/sensitive-lab/write-only/db-password"
  type             = "SecureString"
  value_wo         = ephemeral.random_password.db.result
  value_wo_version = var.db_password_version
}

# Part 4: an ephemeral variable can go into a write-only argument.
resource "aws_ssm_parameter" "api_token" {
  name             = "/sensitive-lab/write-only/api-token"
  type             = "SecureString"
  value_wo         = var.api_token
  value_wo_version = var.api_token_version
}