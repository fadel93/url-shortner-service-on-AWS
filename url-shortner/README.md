# URL Shortener (Lambda + DynamoDB)

This is a simple URL shortener service meant to run in AWS Lambda and store mappings in DynamoDB. It is designed for API Gateway proxy integration.

## Behavior

- `POST /shorten` with JSON body `{ "url": "https://example.com/page" }` returns a short code + short URL. Requires authenticated user (Cognito token in API Gateway).
- `GET /{short}` redirects (302) to the original URL and increments `hits` in the DB. Only allowed for the user that created the short URL.

## DynamoDB Table Schema

- Table name from `DYNAMODB_TABLE_NAME` environment variable
- Partition key: `short_hash` (string)
- Attributes: `original_url`, `created_at`, `hits`

## Environment Variables

- `DYNAMODB_TABLE_NAME` (required)
- `BASE_URL` (optional, used in response payload for shortened URL)

## Deployment

1. Create DynamoDB table:

```hcl
resource "aws_dynamodb_table" "url_shortener" {
  name         = "url-shortener"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "short_hash"

  attribute {
    name = "short_hash"
    type = "S"
  }

  attribute {
    name = "user_id"
    type = "S"
  }

  tags = {
    Name = "url-shortener"
  }
}
```

2. Use this Lambda function in your Terraform module:

```hcl
resource "aws_lambda_function" "url_shortener" {
  function_name = "url-shortener"
  handler       = "index.handler"
  runtime       = "nodejs20.x"
  filename      = "./urls-shortner.zip"  # package code zip

  environment {
    variables = {
      DYNAMODB_TABLE_NAME = aws_dynamodb_table.url_shortener.name
      BASE_URL            = "https://your-api-id.execute-api.us-east-1.amazonaws.com/prod"
    }
  }

  role = aws_iam_role.lambda_role.arn
}
```

3. Add permissions as needed (API Gateway invoke, etc.).
