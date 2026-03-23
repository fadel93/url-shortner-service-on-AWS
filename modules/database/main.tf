resource "aws_dynamodb_table" "this" {
  name         = var.table_name
  billing_mode = var.billing_mode

  hash_key = var.hash_key

  dynamic "attribute" {
    for_each = local.attribute_definitions
    content {
      name = attribute.value.name
      type = attribute.value.type
    }
  }

  dynamic "range_key" {
    for_each = var.range_key != "" ? [1] : []
    content {
      range_key = var.range_key
    }
  }

  provisioned_throughput {
    read_capacity  = var.billing_mode == "PROVISIONED" ? var.read_capacity : null
    write_capacity = var.billing_mode == "PROVISIONED" ? var.write_capacity : null
  }

  tags = var.tags
}
