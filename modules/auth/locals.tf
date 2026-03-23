locals {
  lambda_arn = var.lambda_function_name != "" ? "arn:aws:lambda:${var.region}:${var.account_id}:function:${var.lambda_function_name}" : ""
}