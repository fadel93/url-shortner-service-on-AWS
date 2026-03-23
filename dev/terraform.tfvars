# AWS Configuration
aws_region  = "us-east-1"
environment = "dev"

# API Gateway Configuration
api_gateway_name = "url-shortener-api"
api_stage_name   = "dev"

# Cognito Configuration
cognito_user_pool_name     = "url-shortener-users"
cognito_client_name        = "url-shortener-app"
cognito_identity_pool_name = "url-shortener-identity"
cognito_password_min_length = 8

# Lambda Configuration
lambda_function_name = "url-shortener"
lambda_runtime       = "nodejs20.x"
lambda_handler       = "index.handler"
lambda_memory        = 256
lambda_timeout       = 30

# Source Code Path (relative to dev folder)
urls_shortener_path = "../urls-shortner"

# DynamoDB Configuration
dynamodb_table_name  = "url-shortener"
dynamodb_billing_mode = "PAY_PER_REQUEST"
