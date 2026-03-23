# DynamoDB Module

This Terraform module creates a DynamoDB table for persistent storage in the URL shortener Lambda flow.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | ~> 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| table_name | DynamoDB table name | string | n/a | yes |
| billing_mode | DynamoDB billing mode | string | PAY_PER_REQUEST | no |
| read_capacity | Read units for PROVISIONED | number | 5 | no |
| write_capacity | Write units for PROVISIONED | number | 5 | no |
| hash_key | Primary hash key name | string | short_hash | no |
| range_key | Optional range key name | string | "" | no |
| attributes | Additional attributes | list(object({name=string,type=string})) | [] | no |
| tags | Resource tags | map(string) | {} | no |

## Outputs

| Name | Description |
|------|-------------|
| table_name | Name of the DynamoDB table |
| table_arn | ARN of the DynamoDB table |
| table_id | ID of the DynamoDB table |

## Example

```hcl
module "database" {
  source       = "./modules/database"
  table_name   = "url-shortener"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "short_hash"
  attributes = [
    { name = "user_id", type = "S" }
  ]
  tags = {
    Project = "url-shortener"
  }
}

output "dynamodb_table_name" {
  value = module.database.table_name
}

output "dynamodb_table_arn" {
  value = module.database.table_arn
}
```
