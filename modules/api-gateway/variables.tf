variable "lambda_function_name" {
  description = "Name of the Lambda function to integrate with API Gateway"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "api_name" {
  description = "Name of the API Gateway"
  type        = string
  default     = "lambda-api"
}

variable "stage_name" {
  description = "Stage name for the API Gateway deployment"
  type        = string
  default     = "dev"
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

variable "cognito_user_pool_id" {
  description = "ID of the Cognito User Pool for JWT authorizer"
  type        = string
  default     = ""
}