# A data source with a postcondition: checked when it is read, during plan
data "aws_availability_zones" "available" {
  state = "available"

  lifecycle {
    postcondition {
      condition     = length(self.names) >= 3
      error_message = "This lab expects at least 3 availability zones in the region."
    }
  }
}

# A check block: a failed assert is a warning, never an error
check "feature_flag_is_off" {
  # Scoped data source: only this check can use it
  data "aws_ssm_parameter" "flag" {
    name = aws_ssm_parameter.feature_flag.name
  }

  assert {
    condition     = data.aws_ssm_parameter.flag.value == "off"
    error_message = "The feature flag in Parameter Store is not \"off\". Someone changed it outside Terraform."
  }
}