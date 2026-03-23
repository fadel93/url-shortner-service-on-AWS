locals {
  attribute_definitions = concat([
    {
      name = var.hash_key
      type = "S"
    }
  ], var.range_key != "" ? [{ name = var.range_key, type = "S" }] : [], var.attributes)
}
