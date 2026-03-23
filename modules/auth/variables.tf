variable "user_pool_name" {
  description = "Name of the Cognito User Pool"
  type        = string
}

variable "client_name" {
  description = "Name of the Cognito User Pool Client"
  type        = string
  default     = "app-client"
}

variable "identity_pool_name" {
  description = "Name of the Cognito Identity Pool"
  type        = string
  default     = "identity-pool"
}

variable "password_minimum_length" {
  description = "Minimum length for user passwords"
  type        = number
  default     = 8
}

variable "enable_email_verification" {
  description = "Enable email verification"
  type        = bool
  default     = true
}

variable "enable_phone_number_verification" {
  description = "Enable phone number verification"
  type        = bool
  default     = false
}

variable "auto_verified_attributes" {
  description = "Attributes to auto-verify (email or phone_number or both)"
  type        = list(string)
  default     = ["email"]
}

variable "mfa_configuration" {
  description = "MFA configuration - OPTIONAL, OFF, or ON"
  type        = string
  default     = "OPTIONAL"
  validation {
    condition     = contains(["OPTIONAL", "OFF", "ON"], var.mfa_configuration)
    error_message = "MFA configuration must be OPTIONAL, OFF, or ON"
  }
}

variable "lambda_function_name" {
  description = "Name of the Lambda function to integrate with Cognito"
  type        = string
  default     = ""
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
