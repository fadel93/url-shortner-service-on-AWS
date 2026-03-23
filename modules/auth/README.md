# Auth Module - AWS Cognito

This Terraform module creates a comprehensive AWS Cognito authentication and authorization service for your Lambda functions. It provisions a User Pool for user management, an Identity Pool for federated access, and IAM roles for access control.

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

- `aws_cognito_user_pool` - User directory for managing users and authentication
- `aws_cognito_user_pool_client` - Application client for the User Pool
- `aws_cognito_identity_pool` - Identity Pool for federated access
- `aws_cognito_identity_pool_roles_attachment` - Role attachment for identity pool
- `aws_cognito_user_pool_domain` - Domain for hosted UI authentication
- `aws_iam_role` (authenticated) - IAM role for authenticated users
- `aws_iam_role` (unauthenticated) - IAM role for unauthenticated users
- `aws_iam_role_policy` - Policy allowing authenticated users to invoke Lambda

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_user_pool_name"></a> [user\_pool\_name](#input\_user\_pool\_name) | Name of the Cognito User Pool | `string` | n/a | yes |
| <a name="input_client_name"></a> [client\_name](#input\_client\_name) | Name of the Cognito User Pool Client | `string` | `"app-client"` | no |
| <a name="input_identity_pool_name"></a> [identity\_pool\_name](#input\_identity\_pool\_name) | Name of the Cognito Identity Pool | `string` | `"identity-pool"` | no |
| <a name="input_password_minimum_length"></a> [password\_minimum\_length](#input\_password\_minimum\_length) | Minimum length for user passwords | `number` | `8` | no |
| <a name="input_enable_email_verification"></a> [enable\_email\_verification](#input\_enable\_email\_verification) | Enable email verification | `bool` | `true` | no |
| <a name="input_enable_phone_number_verification"></a> [enable\_phone\_number\_verification](#input\_enable\_phone\_number\_verification) | Enable phone number verification | `bool` | `false` | no |
| <a name="input_auto_verified_attributes"></a> [auto\_verified\_attributes](#input\_auto\_verified\_attributes) | Attributes to auto-verify (email or phone_number or both) | `list(string)` | `["email"]` | no |
| <a name="input_mfa_configuration"></a> [mfa\_configuration](#input\_mfa\_configuration) | MFA configuration - OPTIONAL, OFF, or ON | `string` | `"OPTIONAL"` | no |
| <a name="input_lambda_function_name"></a> [lambda\_function\_name](#input\_lambda\_function\_name) | Name of the Lambda function to integrate with Cognito | `string` | `""` | no |
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | AWS account ID | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_user_pool_id"></a> [user\_pool\_id](#output\_user\_pool\_id) | ID of the Cognito User Pool |
| <a name="output_user_pool_arn"></a> [user\_pool\_arn](#output\_user\_pool\_arn) | ARN of the Cognito User Pool |
| <a name="output_user_pool_endpoint"></a> [user\_pool\_endpoint](#output\_user\_pool\_endpoint) | Endpoint of the Cognito User Pool |
| <a name="output_user_pool_client_id"></a> [user\_pool\_client\_id](#output\_user\_pool\_client\_id) | ID of the Cognito User Pool Client |
| <a name="output_user_pool_client_secret"></a> [user\_pool\_client\_secret](#output\_user\_pool\_client\_secret) | Secret of the Cognito User Pool Client (sensitive) |
| <a name="output_identity_pool_id"></a> [identity\_pool\_id](#output\_identity\_pool\_id) | ID of the Cognito Identity Pool |
| <a name="output_identity_pool_arn"></a> [identity\_pool\_arn](#output\_identity\_pool\_arn) | ARN of the Cognito Identity Pool |
| <a name="output_authenticated_role_arn"></a> [authenticated\_role\_arn](#output\_authenticated\_role\_arn) | ARN of the IAM role for authenticated users |
| <a name="output_unauthenticated_role_arn"></a> [unauthenticated\_role\_arn](#output\_unauthenticated\_role\_arn) | ARN of the IAM role for unauthenticated users |
| <a name="output_user_pool_domain"></a> [user\_pool\_domain](#output\_user\_pool\_domain) | Domain of the Cognito User Pool |
| <a name="output_user_pool_domain_url"></a> [user\_pool\_domain\_url](#output\_user\_pool\_domain\_url) | URL of the Cognito User Pool domain |

## Usage

```hcl
module "auth" {
  source = "./modules/auth"

  user_pool_name        = "babbel-users"
  client_name           = "babbel-app"
  identity_pool_name    = "babbel-identity"
  password_minimum_length = 12
  mfa_configuration     = "OPTIONAL"
  lambda_function_name = "my-lambda-function"
  region                = "us-east-1"

  tags = {
    Environment = "prod"
    Project     = "babbel"
  }
}
```

## Authentication Flow

```
User
  ↓
Cognito User Pool (Authentication)
  ├── Sign-in/Sign-up
  ├── Password reset
  └── MFA (optional)
  ↓
Cognito Identity Pool (Authorization)
  ├── Exchange credentials for AWS temporary credentials
  ├── Authenticated users get IAM role permissions
  └── Can invoke Lambda functions
  ↓
Lambda Function
  ├── Receive authenticated request
  └── Process based on user identity
```

## Key Features

1. **User Authentication**: Secure user sign-up and sign-in with email verification
2. **Multi-Factor Authentication (MFA)**: Optional MFA support for enhanced security
3. **Identity Pool**: Provides AWS credentials for accessing AWS services
4. **IAM Roles**: Separate roles for authenticated and unauthenticated users
5. **Lambda Integration**: Pre-configured IAM policies for Lambda function invocation
6. **Hosted UI**: Domain-based authentication UI for users
7. **Password Policy**: Enforced strong password requirements

## Integration with API Gateway and Lambda

To secure your API Gateway endpoints with Cognito:

1. Use the User Pool ID from `user_pool_id` output as the authorizer
2. Authenticated users automatically get permissions to invoke configured Lambda functions
3. The Identity Pool enables federated access for mobile/web clients

Example Cognito authorizer configuration:

```hcl
resource "aws_api_gateway_authorizer" "cognito" {
  name            = "cognito-authorizer"
  type            = "COGNITO_USER_POOLS"
  rest_api_id     = aws_api_gateway_rest_api.example.id
  provider_arns   = [module.auth.user_pool_arn]
  identity_source = "method.request.header.Authorization"
}
```

## Important Notes

1. **API Gateway Integration**: Use a separate authorizer resource to integrate Cognito with API Gateway
2. **Client Secret**: The user pool client secret is marked as sensitive and will not be displayed in logs
3. **Lambda Permissions**: If you specify a `lambda_function_name`, authenticated users will have permission to invoke it
4. **User Pool Domain**: Domain name is automatically suffixed with the AWS account ID to ensure uniqueness
5. **Email Verification**: Email is required by default. Must be verified before users can sign in
6. **MFA**: Set to OPTIONAL by default, allowing users to enable MFA if they choose

## User Management

Create users programmatically:

```hcl
resource "aws_cognito_user" "example" {
  user_pool_id = module.auth.user_pool_id
  username     = "john.doe@example.com"
  
  attributes = {
    email          = "john.doe@example.com"
    email_verified = true
  }
}
```

Set user passwords:

```hcl
resource "aws_cognito_user_permanent_password" "example" {
  user_pool_id = module.auth.user_pool_id
  username     = aws_cognito_user.example.username
  password     = "TemporaryPassword123!"
  permanent    = true
}
```
