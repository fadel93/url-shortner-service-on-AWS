# Cognito User Pool
resource "aws_cognito_user_pool" "this" {
  name = var.user_pool_name

  password_policy {
    minimum_length    = var.password_minimum_length
    require_lowercase = true
    require_numbers   = true
    require_symbols   = true
    require_uppercase = true
  }

  email_configuration {
    email_sending_account = "COGNITO_DEFAULT"
  }

  auto_verified_attributes = var.auto_verified_attributes
  mfa_configuration        = var.mfa_configuration

  schema {
    name              = "email"
    attribute_data_type = "String"
    required          = true
    mutable           = true
  }

  schema {
    name              = "phone_number"
    attribute_data_type = "String"
    required          = false
    mutable           = true
  }

  tags = var.tags
}

# Cognito User Pool Client
resource "aws_cognito_user_pool_client" "this" {
  name            = var.client_name
  user_pool_id    = aws_cognito_user_pool.this.id
  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_ADMIN_USER_PASSWORD_AUTH"
  ]

  generate_secret = true
  
  prevent_user_existence_errors = "ENABLED"
}

# Cognito Identity Pool
resource "aws_cognito_identity_pool" "this" {
  identity_pool_name             = var.identity_pool_name
  allow_unauthenticated_identities = true

  cognito_identity_providers {
    client_id              = aws_cognito_user_pool_client.this.id
    provider_name          = aws_cognito_user_pool.this.endpoint
    server_side_token_validation = true
  }

  tags = merge(
    var.tags,
    {
      Name = var.identity_pool_name
    }
  )

  depends_on = [
    aws_cognito_user_pool_client.this
  ]
}

# IAM Role for Authenticated Users
resource "aws_iam_role" "authenticated" {
  name = "${var.user_pool_name}-authenticated-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "cognito-identity.amazonaws.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "cognito-identity.amazonaws.com:aud" = aws_cognito_identity_pool.this.id
          }
          ForAllValues = {
            "cognito-identity.amazonaws.com:auth_type" = "authenticated"
          }
        }
      }
    ]
  })

  tags = var.tags
}

# IAM Policy for Authenticated Users to Invoke Lambda
resource "aws_iam_role_policy" "authenticated_lambda" {
  name = "${var.user_pool_name}-authenticated-lambda-policy"
  role = aws_iam_role.authenticated.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "lambda:InvokeFunction"
        ]
        Resource = local.lambda_arn != "" ? [local.lambda_arn, "${local.lambda_arn}:*"] : ["arn:aws:lambda:${var.region}:*:function/*"]
      }
    ]
  })
}

# IAM Role for Unauthenticated Users
resource "aws_iam_role" "unauthenticated" {
  name = "${var.user_pool_name}-unauthenticated-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "cognito-identity.amazonaws.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "cognito-identity.amazonaws.com:aud" = aws_cognito_identity_pool.this.id
          }
          ForAllValues = {
            "cognito-identity.amazonaws.com:auth_type" = "unauthenticated"
          }
        }
      }
    ]
  })

  tags = var.tags
}

# Identity Pool Role Attachment for Authenticated Users
resource "aws_cognito_identity_pool_roles_attachment" "main" {
  identity_pool_id = aws_cognito_identity_pool.this.id

  roles = {
    authenticated   = aws_iam_role.authenticated.arn
    unauthenticated = aws_iam_role.unauthenticated.arn
  }
}

# Cognito User Pool Domain (for hosted UI)
resource "aws_cognito_user_pool_domain" "this" {
  domain       = "${var.user_pool_name}-${data.aws_caller_identity.current.account_id}"
  user_pool_id = aws_cognito_user_pool.this.id
}

# Data source to get current AWS account ID
data "aws_caller_identity" "current" {}
