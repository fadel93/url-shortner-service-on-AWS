# IAM Role for Lambda Function
resource "aws_iam_role" "lambda_role" {
  name = "${var.function_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# IAM Policy for Lambda Function
resource "aws_iam_role_policy" "lambda_policy" {
  name = "${var.function_name}-policy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([
      # CloudWatch Logs permissions
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/lambda/${var.function_name}:*"
      }
    ],
    # DynamoDB permissions (if table specified)
    var.dynamodb_table_arn != "" ? [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ]
        Resource = [
          var.dynamodb_table_arn,
          "${var.dynamodb_table_arn}/index/*"
        ]
      }
    ] : [],
    # Cognito permissions (if User Pool specified)
    var.cognito_user_pool_arn != "" ? [
      {
        Effect = "Allow"
        Action = [
          "cognito-idp:AdminGetUser",
          "cognito-idp:AdminListGroupsForUser",
          "cognito-idp:GetUser",
          "cognito-idp:ListUsers"
        ]
        Resource = var.cognito_user_pool_arn
      }
    ] : []
    )
  })
}

# CloudWatch Log Group for Lambda
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = 30
  tags              = var.tags
}

# Lambda Function
resource "aws_lambda_function" "this" {
  function_name = var.function_name
  role          = aws_iam_role.lambda_role.arn
  handler       = var.handler
  runtime       = var.runtime
  memory_size   = var.memory_size
  timeout       = var.timeout
  architectures = var.architectures

  # Source code hash for tracking changes and triggering redeploys
  source_code_hash = var.source_code_hash != "" ? var.source_code_hash : null

  # Environment variables
  dynamic "environment" {
    for_each = length(var.environment_variables) > 0 ? [1] : []
    content {
      variables = merge(
        var.environment_variables,
        {
          DYNAMODB_TABLE_NAME = var.dynamodb_table_name
          COGNITO_USER_POOL_ID = var.cognito_user_pool_id
        }
      )
    }
  }

  # Source code configuration
  dynamic "filename" {
    for_each = var.source_code_path != "" ? [1] : []
    content {
      filename = var.source_code_path
    }
  }

  # If no source code provided, create a placeholder
  dynamic "filename" {
    for_each = var.source_code_path == "" ? [1] : []
    content {
      filename = data.archive_file.placeholder[0].output_path
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_policy,
    aws_cloudwatch_log_group.lambda_logs
  ]

  tags = var.tags
}

# Placeholder source code (if no source provided)
data "archive_file" "placeholder" {
  count = var.source_code_path == "" ? 1 : 0

  type        = "zip"
  output_path = "${path.module}/placeholder.zip"

  source {
    content  = <<EOF
def lambda_handler(event, context):
    """
    Placeholder Lambda function.
    Replace with your actual code.
    """
    return {
        'statusCode': 200,
        'body': 'Hello from ${var.function_name}!'
    }
EOF
    filename = "lambda_function.py"
  }
}

# Lambda Permission for API Gateway (if needed)
resource "aws_lambda_permission" "api_gateway" {
  count = var.cognito_user_pool_id != "" ? 1 : 0

  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "arn:aws:apigateway:${var.region}::/restapis/*/*/*"
}