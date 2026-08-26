variable "vpc_id" {
  type = string
}

variable "availability_zones" {
  type = list(string)
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "name" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}