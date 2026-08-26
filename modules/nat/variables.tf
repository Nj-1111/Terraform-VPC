variable "nat_gateway_count" {
  type = number

  validation {
    condition     = contains([1, 2], var.nat_gateway_count)
    error_message = "nat_gateway_count must be 1 or 2."
  }
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "name" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}