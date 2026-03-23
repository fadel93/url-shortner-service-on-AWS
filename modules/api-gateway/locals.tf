locals {
  lambda_arn = var.lambda_function_name != "" ? "arn:aws:lambda:${var.region}:${var.account_id}:function:${var.lambda_function_name}" : ""
  lambda_invoke_arn = "arn:aws:apigateway:${var.region}:lambda:path/2015-03-31/functions/arn:aws:lambda:${var.region}:${var.account_id}:function:${var.lambda_function_name}/invocations"
}