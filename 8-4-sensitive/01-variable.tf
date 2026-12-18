# sensitive: hidden in plan and apply output, but still saved in state
variable "db_password" {
  description = "Password you supply. Set it with TF_VAR_db_password, never in a committed file."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 12
    error_message = "db_password must be at least 12 characters."
  }
}

# ephemeral: never saved in state or in a plan file
variable "api_token" {
  description = "Token you supply. Set it with TF_VAR_api_token."
  type        = string
  ephemeral   = true
}

variable "db_password_version" {
  description = "Bump to send a new generated password to the write-only argument"
  type        = number
  default     = 1
}

variable "api_token_version" {
  description = "Bump to send a new api_token to the write-only argument"
  type        = number
  default     = 1
}