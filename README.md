# Development Environment - Complete URL Shortener Infrastructure

This Terraform configuration orchestrates the complete URL shortener application with automatic code-based Lambda function updates.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                     API Gateway                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  POST /shorten  │  GET /{short_code}                       │ │
│  └────────────────────────────────────────────────────────────┘ │
│            ↓                        ↓                             │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │           Cognito User Pool Authorizer                     │ │
│  └────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────────┐
│                  AWS Lambda Function                             │
│  (nodejs20.x | urls-shortner source | auto-redeploy on changes) │
└─────────────────────────────────────────────────────────────────┘
         ↓                                  ↓
┌──────────────────────┐    ┌─────────────────────────┐
│   DynamoDB Table     │    │  Cognito User Pool      │
│  (url-shortener)     │    │  (Authentication)       │
│  - short_hash (PK)   │    │  - User Identity        │
│  - user_id           │    │  - MFA Support          │
│  - original_url      │    │  - JWT Tokens           │
│  - created_at        │    │  - Identity Pool        │
│  - hits              │    │                         │
└──────────────────────┘    └─────────────────────────┘
```

## Modules Used

1. **auth** - AWS Cognito for user authentication
2. **api-gateway** - REST API with multiple HTTP methods
3. **compute** - AWS Lambda with code-based versioning
4. **database** - DynamoDB for persistent storage

## Key Features

### 1. Automatic Lambda Redeploy on Code Changes

The configuration monitors the `urls-shortner` directory and automatically redeploys the Lambda function when code changes:

```hcl
data "archive_file" "lambda_source" {
  source_dir  = "${path.module}/../urls-shortner"
  output_path = "${path.module}/.terraform/lambda-source.zip"
}

module "compute" {
  source_code_hash = data.archive_file.lambda_source.output_base64sha256
}
```

**How it works:**
- Terraform computes SHA256 hash of the urls-shortner folder
- When files change, the hash changes
- Lambda detects hash change and redeploys with new code
- No manual deployment needed

### 2. Cognito Authentication

- User registration and authentication
- JWT token-based API access
- MFA support (optional)
- Identity Pool for AWS credential exchange

### 3. Per-User URL Isolation

- Each user can only see/access their own shortened URLs
- User ID automatically extracted from Cognito JWT
- DynamoDB queries filtered by `user_id`

### 4. Multi-Endpoint API

- `POST /shorten` - Create a new short URL (requires authentication)
- `GET /{short_code}` - Redirect to original URL (requires authentication)

## Prerequisites

- AWS CLI configured with credentials
- Terraform installed (>= 1.0)
- Node.js 20.x runtime available (for local testing)

## Deployment

### 1. Initialize Terraform

```bash
cd dev
terraform init
```

### 2. Plan Deployment

```bash
terraform plan -out=tfplan
```

### 3. Apply Configuration

```bash
terraform apply tfplan
```

### 4. Get Outputs

```bash
terraform output api_gateway_url
terraform output cognito_user_pool_id
terraform output dynamodb_table_name
```

## Usage Examples

### 1. Register a User

```bash
USER_POOL_ID=$(terraform output -raw cognito_user_pool_id)
aws cognito-idp admin-create-user \
  --user-pool-id $USER_POOL_ID \
  --username john@example.com \
  --message-action SUPPRESS \
  --temporary-password TempP@ssw0rd123!
```

### 2. Get Authentication Token

```bash
CLIENT_ID=$(terraform output -raw cognito_user_pool_client_id)
USER_POOL_DOMAIN=$(terraform output -raw cognito_user_pool_domain)

# Authenticate and get token (use your auth flow)
# This typically requires redirecting to Cognito hosted UI or using developer credentials
```

### 3. Shorten a URL

```bash
API_URL=$(terraform output -raw api_gateway_url)

curl -X POST "${API_URL}shorten" \
  -H "Authorization: Bearer <ID_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{"url":"https://example.com/very/long/path"}'

# Response:
# {
#   "short_code": "abc12345",
#   "short_url": "https://api-id.execute-api.region.amazonaws.com/dev/abc12345",
#   "original_url": "https://example.com/very/long/path"
# }
```

### 4. Redirect to Original URL

```bash
# Browser or curl automatically follows redirect
curl -L -H "Authorization: Bearer <ID_TOKEN>" \
  "https://api-id.execute-api.region.amazonaws.com/dev/abc12345"

# Returns: HTTP 302 Location: https://example.com/very/long/path
```

## Configuration Variables

Edit `terraform.tfvars` or pass via CLI:

```hcl
aws_region              = "us-east-1"
environment             = "dev"
api_gateway_name        = "url-shortener-api"
api_stage_name          = "dev"
cognito_user_pool_name  = "url-shortener-users"
lambda_function_name    = "url-shortener"
lambda_memory           = 256
lambda_timeout          = 30
dynamodb_table_name     = "url-shortener"
dynamodb_billing_mode   = "PAY_PER_REQUEST"
urls_shortener_path     = "../urls-shortner"
```

## Monitoring and Logging

### CloudWatch Logs

```bash
aws logs tail /aws/lambda/url-shortener --follow
```

### DynamoDB Metrics

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/DynamoDB \
  --metric-name ConsumedWriteCapacityUnits \
  --dimensions Name=TableName,Value=url-shortener \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 3600 \
  --statistics Sum
```

### Lambda Metrics

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/Lambda \
  --metric-name Duration \
  --dimensions Name=FunctionName,Value=url-shortener \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 3600 \
  --statistics Average Mean
```

## Cleanup

Destroy all resources:

```bash
terraform destroy
```

## Cost Optimization

### Development Recommendations

1. **DynamoDB**: Use `PAY_PER_REQUEST` billing (no minimum charges)
2. **Lambda**: 256MB memory is sufficient for URL shortening
3. **API Gateway**: No charges for requests under free tier
4. **Cognito**: Free tier covers up to 50,000 monthly active users

### Production Recommendations

1. **DynamoDB**: Consider `PROVISIONED` mode if you have predictable traffic
2. **Lambda**: Monitor duration and optimize memory allocation
3. **Caching**: Add CloudFront for frequently accessed short URLs
4. **WAF**: Consider AWS WAF on API Gateway for DDoS protection

## Troubleshooting

### Lambda Redeploy Not Triggering

If you edit code in `urls-shortner/` but Lambda doesn't update:
1. Check `terraform apply` output for changes
2. Verify `source_code_hash` in plan output changed
3. Run `terraform apply` again

### API Returns 401 Unauthorized

- Ensure `Authorization: Bearer <TOKEN>` header is included
- Verify token is valid JWT from Cognito
- Check token hasn't expired (tokens typically valid for 1 hour)

### DynamoDB Throttling

If using `PROVISIONED` mode:
- Monitor consumed capacity in CloudWatch
- Increase read/write capacity in module variables
- Consider switching to `PAY_PER_REQUEST`

## Security Best Practices

1. **State File**: Use S3 backend with encryption (see versions.tf)
2. **Secrets**: Never commit `.tfvars` with sensitive values
3. **IAM**: Use least-privilege roles (automatic in modules)
4. **Cognito**: Enable MFA for production
5. **API**: Consider adding rate limiting with API Gateway throttle settings
6. **DynamoDB**: Enable point-in-time recovery for production

## Next Steps

1. Customize domain names (use Route 53)
2. Add custom authorizers for fine-grained access control
3. Implement analytics tracking for shortened URLs
4. Set up CI/CD pipeline for automatic deployments
5. Add email notifications on URL creation
6. Integrate AWS WAF service to protect the project from any malicious traffic
7. COnfigure remote state to be on S3 bucket