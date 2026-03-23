variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

# API Gateway variables
variable "api_gateway_name" {
  description = "Name of the API Gateway"
  type        = string
  default     = "url-shortener-api"
}

variable "api_stage_name" {
  description = "API Gateway stage name"
  type        = string
  default     = "dev"
}

# Cognito variables
variable "cognito_user_pool_name" {
  description = "Cognito User Pool name"
  type        = string
  default     = "url-shortener-users"
}

variable "cognito_client_name" {
  description = "Cognito User Pool Client name"
  type        = string
  default     = "url-shortener-app"
}

variable "cognito_identity_pool_name" {
  description = "Cognito Identity Pool name"
  type        = string
  default     = "url-shortener-identity"
}

variable "cognito_password_min_length" {
  description = "Minimum password length for Cognito"
  type        = number
  default     = 8
}

# Lambda variables
variable "lambda_function_name" {
  description = "Lambda function name"
  type        = string
  default     = "url-shortener"
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "nodejs20.x"
}

variable "lambda_handler" {
  description = "Lambda handler"
  type        = string
  default     = "index.handler"
}

variable "lambda_memory" {
  description = "Lambda memory size in MB"
  type        = number
  default     = 256
}

variable "lambda_timeout" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 30
}

variable "urls_shortener_path" {
  description = "Path to the urls-shortener source code"
  type        = string
  default     = "../urls-shortner"
}

# DynamoDB variables
variable "dynamodb_table_name" {
  description = "DynamoDB table name"
  type        = string
  default     = "url-shortener"
}

variable "dynamodb_billing_mode" {
  description = "DynamoDB billing mode"
  type        = string
  default     = "PAY_PER_REQUEST"
}
