output "api_gateway_url" {
  description = "Base URL for the URL Shortener API"
  value       = module.api_gateway.api_endpoint
}

output "api_gateway_invoke_url" {
  description = "Full invoke URL for the API"
  value       = "${module.api_gateway.api_endpoint}/${var.api_stage_name}"
}

output "shorten_endpoint" {
  description = "Endpoint to shorten URLs (POST)"
  value       = "${module.api_gateway.api_endpoint}/${var.api_stage_name}/shorten"
}

output "lambda_function_name" {
  description = "Lambda function name"
  value       = module.compute.function_name
}

output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = module.compute.function_arn
}

output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = module.database.table_name
}

output "dynamodb_table_arn" {
  description = "DynamoDB table ARN"
  value       = module.database.table_arn
}

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.auth.user_pool_id
}

output "cognito_user_pool_domain" {
  description = "Cognito User Pool Domain"
  value       = module.auth.user_pool_domain
}

output "cognito_identity_pool_id" {
  description = "Cognito Identity Pool ID"
  value       = module.auth.identity_pool_id
}

output "cognito_user_pool_client_id" {
  description = "Cognito App Client ID"
  value       = module.auth.user_pool_client_id
  sensitive   = true
}

output "lambda_source_code_hash" {
  description = "Hash of Lambda source code (for tracking changes)"
  value       = data.archive_file.lambda_source.output_base64sha256
  sensitive   = true
}

output "aws_region" {
  description = "AWS Region"
  value       = data.aws_region.current.name
}

output "aws_account_id" {
  description = "AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
  sensitive   = true
}