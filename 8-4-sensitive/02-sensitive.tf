# Part 1: a sensitive variable written to a normal argument.
# SecureString on the AWS-managed aws/ssm key is free in the standard tier.
resource "aws_ssm_parameter" "db_password_classic" {
  name  = "/sensitive-lab/classic/db-password"
  type  = "SecureString"
  value = var.db_password
}

# Part 2: a generated password. The provider marks result as sensitive,
# but the value is stored in state.
resource "random_password" "classic" {
  length  = 20
  special = false
}

resource "aws_ssm_parameter" "random_classic" {
  name  = "/sensitive-lab/classic/random-password"
  type  = "SecureString"
  value = random_password.classic.result
}