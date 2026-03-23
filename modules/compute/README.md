# Compute Module - AWS Lambda

This Terraform module creates an AWS Lambda function designed to integrate with Cognito authentication, API Gateway, and DynamoDB services. It provides a complete serverless compute solution with proper IAM permissions and monitoring.

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 5.0 |

## Resources Created

This module creates the following AWS resources:

- `aws_lambda_function` - The Lambda function itself
- `aws_iam_role` - IAM execution role for the Lambda function
- `aws_iam_role_policy` - IAM policy with necessary permissions
- `aws_cloudwatch_log_group` - CloudWatch log group for function logs
- `aws_lambda_permission` - Permission for API Gateway to invoke the function (when Cognito is configured)

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_function_name"></a> [function\_name](#input\_function\_name) | Name of the Lambda function | `string` | n/a | yes |
| <a name="input_runtime"></a> [runtime](#input\_runtime) | Runtime environment for the Lambda function | `string` | `"python3.9"` | no |
| <a name="input_handler"></a> [handler](#input\_handler) | Function entrypoint in your code | `string` | `"lambda_function.lambda_handler"` | no |
| <a name="input_memory_size"></a> [memory\_size](#input\_memory\_size) | Amount of memory in MB your Lambda function can use at runtime | `number` | `256` | no |
| <a name="input_timeout"></a> [timeout](#input\_timeout) | Amount of time your Lambda function has to run in seconds | `number` | `30` | no |
| <a name="input_environment_variables"></a> [environment\_variables](#input\_environment\_variables) | Environment variables for the Lambda function | `map(string)` | `{}` | no |
| <a name="input_dynamodb_table_name"></a> [dynamodb\_table\_name](#input\_dynamodb\_table\_name) | Name of the DynamoDB table the Lambda function will access | `string` | `""` | no |
| <a name="input_dynamodb_table_arn"></a> [dynamodb\_table\_arn](#input\_dynamodb\_table\_arn) | ARN of the DynamoDB table the Lambda function will access | `string` | `""` | no |
| <a name="input_cognito_user_pool_id"></a> [cognito\_user\_pool\_id](#input\_cognito\_user\_pool\_id) | ID of the Cognito User Pool for authentication validation | `string` | `""` | no |
| <a name="input_cognito_user_pool_arn"></a> [cognito\_user\_pool\_arn](#input\_cognito\_user\_pool\_arn) | ARN of the Cognito User Pool for authentication validation | `string` | `""` | no |
| <a name="input_source_code_path"></a> [source\_code\_path](#input\_source\_code\_path) | Path to the Lambda function source code (zip file or directory) | `string` | `""` | no |
| <a name="input_architectures"></a> [architectures](#input\_architectures) | Instruction set architecture for the Lambda function | `list(string)` | `["x86_64"]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to resources | `map(string)` | `{}` | no |
| <a name="input_region"></a> [region](#input\_region) | AWS region | `string` | n/a | yes |
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | AWS account ID | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_function_name"></a> [function\_name](#output\_function\_name) | Name of the Lambda function |
| <a name="output_function_arn"></a> [function\_arn](#output\_function\_arn) | ARN of the Lambda function |
| <a name="output_function_invoke_arn"></a> [function\_invoke\_arn](#output\_function\_invoke\_arn) | Invoke ARN of the Lambda function |
| <a name="output_function_version"></a> [function\_version](#output\_function\_version) | Version of the Lambda function |
| <a name="output_function_qualified_arn"></a> [function\_qualified\_arn](#output\_function\_qualified\_arn) | Qualified ARN of the Lambda function |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the IAM role for the Lambda function |
| <a name="output_role_name"></a> [role\_name](#output\_role\_name) | Name of the IAM role for the Lambda function |
| <a name="output_log_group_name"></a> [log\_group\_name](#output\_log\_group\_name) | Name of the CloudWatch log group for the Lambda function |
| <a name="output_log_group_arn"></a> [log\_group\_arn](#output\_log\_group\_arn) | ARN of the CloudWatch log group for the Lambda function |

## Usage

### Basic Usage

```hcl
module "lambda" {
  source = "./modules/compute"

  function_name = "my-lambda-function"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  memory_size   = 512
  timeout       = 60

  region     = "us-east-1"
  account_id = "123456789012"

  tags = {
    Environment = "prod"
    Project     = "babbel"
  }
}
```

### With DynamoDB Integration

```hcl
module "lambda" {
  source = "./modules/compute"

  function_name        = "my-lambda-function"
  dynamodb_table_name  = "my-table"
  dynamodb_table_arn   = "arn:aws:dynamodb:us-east-1:123456789012:table/my-table"

  region     = "us-east-1"
  account_id = "123456789012"
}
```

### With Cognito Integration

```hcl
module "lambda" {
  source = "./modules/compute"

  function_name          = "my-lambda-function"
  cognito_user_pool_id   = "us-east-1_ABC123DEF"
  cognito_user_pool_arn  = "arn:aws:cognito-idp:us-east-1:123456789012:userpool/us-east-1_ABC123DEF"

  region     = "us-east-1"
  account_id = "123456789012"
}
```

### With Source Code

```hcl
module "lambda" {
  source = "./modules/compute"

  function_name     = "my-lambda-function"
  source_code_path  = "./lambda-code.zip"

  region     = "us-east-1"
  account_id = "123456789012"
}
```

## Architecture

```
API Gateway (with Cognito Authorizer)
    ↓
Lambda Function
    ├── IAM Role & Policies
    │   ├── CloudWatch Logs
    │   ├── DynamoDB Access (optional)
    │   └── Cognito User Pool Access (optional)
    ├── Environment Variables
    │   ├── DYNAMODB_TABLE_NAME
    │   └── COGNITO_USER_POOL_ID
    └── CloudWatch Log Group
        ↓
DynamoDB Table (optional)
```

## Integration Features

### Cognito Integration

When `cognito_user_pool_id` and `cognito_user_pool_arn` are provided:

- Lambda function gets permissions to access Cognito User Pool
- Environment variable `COGNITO_USER_POOL_ID` is automatically set
- Function can validate JWT tokens and access user information
- API Gateway permission is automatically granted

### DynamoDB Integration

When `dynamodb_table_name` and `dynamodb_table_arn` are provided:

- Lambda function gets full CRUD permissions on the DynamoDB table
- Environment variable `DYNAMODB_TABLE_NAME` is automatically set
- Function can perform GetItem, PutItem, UpdateItem, DeleteItem, Query, and Scan operations

### API Gateway Integration

The module automatically creates permissions for API Gateway to invoke the Lambda function when Cognito is configured, enabling seamless integration with your API Gateway module.

## Source Code Options

### Option 1: Local ZIP File

```hcl
source_code_path = "./path/to/lambda-code.zip"
```

### Option 2: Placeholder (for initial setup)

If no source code path is provided, a placeholder Python function is created that returns a simple "Hello" message.

## Lambda Function Template

Here's a sample Python Lambda function that integrates with Cognito and DynamoDB:

```python
import json
import boto3
import os
from decimal import Decimal

# Initialize clients
dynamodb = boto3.resource('dynamodb')
cognito = boto3.client('cognito-idp')

# Get environment variables
TABLE_NAME = os.environ.get('DYNAMODB_TABLE_NAME')
USER_POOL_ID = os.environ.get('COGNITO_USER_POOL_ID')

table = dynamodb.Table(TABLE_NAME) if TABLE_NAME else None

def lambda_handler(event, context):
    """
    Sample Lambda function with Cognito and DynamoDB integration
    """

    # Extract user information from Cognito JWT (if using API Gateway authorizer)
    user_id = None
    if 'requestContext' in event and 'authorizer' in event['requestContext']:
        claims = event['requestContext']['authorizer']['claims']
        user_id = claims.get('sub')  # Cognito user ID

    # Handle different HTTP methods
    http_method = event.get('httpMethod', 'GET')

    try:
        if http_method == 'GET':
            # Get user data from DynamoDB
            if user_id and table:
                response = table.get_item(Key={'user_id': user_id})
                user_data = response.get('Item', {})
                return {
                    'statusCode': 200,
                    'body': json.dumps(user_data, default=str)
                }
            else:
                return {
                    'statusCode': 200,
                    'body': json.dumps({'message': 'Hello from Lambda!'})
                }

        elif http_method == 'POST':
            # Create/update user data in DynamoDB
            if user_id and table:
                body = json.loads(event.get('body', '{}'))
                body['user_id'] = user_id
                table.put_item(Item=body)
                return {
                    'statusCode': 201,
                    'body': json.dumps({'message': 'Data created successfully'})
                }

        return {
            'statusCode': 400,
            'body': json.dumps({'error': 'Unsupported method'})
        }

    except Exception as e:
        return {
            'statusCode': 500,
            'body': json.dumps({'error': str(e)})
        }
```

## Important Notes

1. **Source Code**: Provide either `source_code_path` or `s3_bucket` + `s3_key`. If neither is provided, a placeholder function is created.

2. **Permissions**: The IAM policy automatically includes necessary permissions based on the services you configure (DynamoDB, Cognito).

3. **Environment Variables**: `DYNAMODB_TABLE_NAME` and `COGNITO_USER_POOL_ID` are automatically added to the function's environment.

4. **API Gateway Integration**: When Cognito is configured, API Gateway permission is automatically granted with a wildcard source ARN.

5. **CloudWatch Logs**: A log group is created with 30-day retention. Logs are automatically available for monitoring.

6. **Memory and Timeout**: Default to 256MB and 30 seconds. Adjust based on your function's needs.

7. **Architecture**: Supports both x86_64 and arm64 architectures.

## Monitoring and Logging

- CloudWatch Logs are automatically configured
- Log group retention is set to 30 days
- Function metrics are available in CloudWatch
- X-Ray tracing can be enabled by adding the appropriate IAM permissions

## Cost Optimization

- Use appropriate memory allocation (128MB minimum, increase in 64MB increments)
- Set timeout to the minimum required for your function
- Consider using ARM64 architecture for cost savings
- Monitor function duration and optimize code accordingly