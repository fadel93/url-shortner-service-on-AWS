# Archive the Lambda source code from urls-shortener folder
# This creates a ZIP file and computes its hash for change detection
data "archive_file" "lambda_source" {
  type        = "zip"
  source_dir  = "${path.module}/${var.urls_shortener_path}"
  output_path = "${path.module}/.terraform/lambda-source.zip"
}

# ============================================================================
# DynamoDB - Persistent Layer
# ============================================================================

module "database" {
  source = "../modules/database"

  table_name   = var.dynamodb_table_name
  billing_mode = var.dynamodb_billing_mode
  hash_key     = "short_hash"

  attributes = [
    { name = "user_id", type = "S" }
  ]

  tags = {
    Name = var.dynamodb_table_name
  }
}

# ============================================================================
# Cognito - Authentication
# ============================================================================

module "auth" {
  source = "../modules/auth"

  user_pool_name             = var.cognito_user_pool_name
  client_name                = var.cognito_client_name
  identity_pool_name         = var.cognito_identity_pool_name
  password_minimum_length    = var.cognito_password_min_length
  mfa_configuration          = "OPTIONAL"
  enable_email_verification  = true
  lambda_function_name       = var.lambda_function_name

  region    = var.aws_region
  account_id = data.aws_caller_identity.current.account_id

  tags = {
    Name = var.cognito_user_pool_name
  }
}

# ============================================================================
# API Gateway - HTTP API
# ============================================================================

module "api_gateway" {
  source = "../modules/api-gateway"

  api_name             = var.api_gateway_name
  stage_name           = var.api_stage_name
  lambda_function_name = var.lambda_function_name
  cognito_user_pool_id = module.auth.user_pool_id

  region    = var.aws_region
  account_id = data.aws_caller_identity.current.account_id

  tags = {
    Name = var.api_gateway_name
  }
}

# ============================================================================
# Lambda - Compute
# ============================================================================

module "compute" {
  source = "../modules/compute"

  function_name         = var.lambda_function_name
  runtime               = var.lambda_runtime
  handler               = var.lambda_handler
  memory_size           = var.lambda_memory
  timeout               = var.lambda_timeout
  source_code_path      = data.archive_file.lambda_source.output_path

  # DynamoDB integration
  dynamodb_table_name = module.database.table_name
  dynamodb_table_arn  = module.database.table_arn

  # Cognito integration
  cognito_user_pool_id  = module.auth.user_pool_id
  cognito_user_pool_arn = module.auth.user_pool_arn

  # Environment variables
  environment_variables = {
    BASE_URL = "${module.api_gateway.api_endpoint}/${var.api_stage_name}"
  }

  region     = var.aws_region
  account_id = data.aws_caller_identity.current.account_id

  tags = {
    Name = var.lambda_function_name
  }

  # Trigger redeploy on source code changes using the archive hash
  source_code_hash = data.archive_file.lambda_source.output_base64sha256

  depends_on = [
    module.database,
    module.auth
  ]
}
