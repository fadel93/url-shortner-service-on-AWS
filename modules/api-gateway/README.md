# API Gateway Module

This Terraform module creates an AWS API Gateway HTTP API (v2) that integrates with AWS Lambda functions using the AWS_PROXY integration type. It supports JWT authorization with Amazon Cognito User Pools.

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 4.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 4.0 |

## Resources Created

This module creates the following AWS resources:

- `aws_apigatewayv2_api` - The HTTP API
- `aws_apigatewayv2_authorizer` - JWT authorizer (if Cognito User Pool is configured)
- `aws_apigatewayv2_integration` - Integration with Lambda function (AWS_PROXY type)
- `aws_apigatewayv2_route` - API route (catch-all `ANY /{proxy+}`)
- `aws_apigatewayv2_stage` - API stage with auto-deploy
- `aws_cloudwatch_log_group` - Access logs for API Gateway
- `aws_lambda_permission` - Permission for API Gateway to invoke Lambda



## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_lambda_function_name"></a> [lambda\_function\_name](#input\_lambda\_function\_name) | Name of the Lambda function to integrate with API Gateway | `string` | n/a | yes |
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | AWS account ID | `string` | n/a | yes |
| <a name="input_api_name"></a> [api\_name](#input\_api\_name) | Name of the API Gateway | `string` | `"lambda-api"` | no |
| <a name="input_stage_name"></a> [stage\_name](#input\_stage\_name) | Stage name for the API Gateway deployment | `string` | `"dev"` | no |
| <a name="input_cognito_user_pool_id"></a> [cognito\_user\_pool\_id](#input\_cognito\_user\_pool\_id) | ID of the Cognito User Pool for JWT authorizer | `string` | `""` | no |
| <a name="input_region"></a> [region](#input\_region) | AWS region | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to resources | `map(string)` | `{}` | no |


## Outputs

| Name | Description |
|------|-------------|
| <a name="output_api_id"></a> [api\_id](#output\_api\_id) | ID of the API Gateway |
| <a name="output_api_endpoint"></a> [api\_endpoint](#output\_api\_endpoint) | Endpoint URL of the API Gateway |
| <a name="output_api_arn"></a> [api\_arn](#output\_api\_arn) | ARN of the API Gateway |
| <a name="output_execution_arn"></a> [execution\_arn](#output\_execution\_arn) | Execution ARN of the API Gateway |
| <a name="output_api_gateway_execution_arn"></a> [api\_gateway\_execution\_arn](#output\_api\_gateway\_execution\_arn) | Execution ARN of the API Gateway |
| <a name="output_invoke_url"></a> [invoke\_url](#output\_invoke\_url) | URL to invoke the API Gateway |
| <a name="output_deployment_id"></a> [deployment\_id](#output\_deployment\_id) | ID of the API Gateway deployment |
| <a name="output_stage_name"></a> [stage\_name](#output\_stage\_name) | Stage name of the API Gateway deployment |


## Usage

```hcl
module "api_gateway" {
  source = "./modules/api-gateway"

  lambda_function_name = "my-lambda-function"
  api_name           = "my-api"
  stage_name         = "prod"
  path_part          = "greet"
  http_methods       = ["GET", "POST"]
  region             = "us-east-1"
  

}
```

## Architecture

This module creates a REST API with the following structure:

```
API Gateway
├── Resource: /{path_part} (e.g., /hello)
│   ├── Method: {http_method_1} (e.g., GET)
│   │   └── Integration: AWS_PROXY -> Lambda Function
│   │       └── Responses: 200 OK
│   ├── Method: {http_method_2} (e.g., POST)
│   │   └── Integration: AWS_PROXY -> Lambda Function
│   │       └── Responses: 200 OK
│   └── ... (additional methods as configured)
└── Deployment: {stage_name} (e.g., dev)
    └── Invoke URL: https://{api-id}.execute-api.{region}.amazonaws.com/{stage}
```

The module supports multiple HTTP methods (GET, POST, PUT, DELETE, etc.) for the same resource path, all integrating with the same Lambda function.

## Important Notes

1. **Lambda Permissions**: This module does not create the Lambda permission resource. You must ensure that the Lambda function grants API Gateway permission to invoke it. This should be done in your Lambda module or root configuration using `aws_lambda_permission`.

2. **Integration Type**: Uses `AWS_PROXY` integration type, which is recommended for Lambda functions. This automatically handles request/response transformation and passes the full event to Lambda.

3. **Authorization**: Currently configured with `NONE` authorization. Add authentication/authorization as needed.

4. **CORS**: CORS headers are not configured. Add them if your API needs cross-origin requests.



## Example Lambda Permission

In your Lambda module or root configuration, add:

```hcl
resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.example.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${module.api_gateway.api_gateway_execution_arn}/*/*"
}
```