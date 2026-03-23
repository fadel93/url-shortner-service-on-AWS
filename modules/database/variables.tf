variable "table_name" {
  description = "DynamoDB table name"
  type        = string
}

variable "billing_mode" {
  description = "DynamoDB billing mode"
  type        = string
  default     = "PAY_PER_REQUEST"
  validation {
    condition     = contains(["PAY_PER_REQUEST", "PROVISIONED"], var.billing_mode)
    error_message = "billing_mode must be PAY_PER_REQUEST or PROVISIONED"
  }
}

variable "read_capacity" {
  description = "Provisioned read capacity units (only for PROVISIONED billing)"
  type        = number
  default     = 5
}

variable "write_capacity" {
  description = "Provisioned write capacity units (only for PROVISIONED billing)"
  type        = number
  default     = 5
}

variable "hash_key" {
  description = "Primary hash key attribute name"
  type        = string
  default     = "short_hash"
}

variable "range_key" {
  description = "Optional sort key attribute name (set empty string to disable)"
  type        = string
  default     = ""
}

variable "attributes" {
  description = "Additional attribute definitions (besides hash/range key)"
  type = list(object({
    name = string
    type = string
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to the DynamoDB table"
  type        = map(string)
  default     = {}
}
