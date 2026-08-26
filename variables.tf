variable "region" {
  description = "AWS region to deploy into"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "availability_zones" {
  description = "List of exactly 2 AZs to spread the subnets across (AZ chooser)"
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Exactly 2 availability zones must be provided."
  }
}

variable "public_subnet_cidrs" {
  description = "List of exactly 2 CIDR blocks for the public subnets"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly 2 public subnet CIDRs must be provided."
  }
}

variable "private_subnet_cidrs" {
  description = "List of exactly 2 CIDR blocks for the private subnets"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Exactly 2 private subnet CIDRs must be provided."
  }
}

variable "nat_gateway_count" {
  description = <<-EOT
    1 = single NAT gateway in public subnet 1, shared by both private subnets (default, cheaper)
    2 = one NAT gateway per public subnet/AZ, each private subnet uses the NAT in its own AZ (HA)
  EOT
  type        = number
  default     = 1

  validation {
    condition     = contains([1, 2], var.nat_gateway_count)
    error_message = "nat_gateway_count must be either 1 or 2."
  }
}

variable "project_name" {
  description = "Project/name prefix used for tagging and naming resources"
  type        = string
  default     = "myproject"
}

variable "environment" {
  description = "Environment name (e.g. dev, staging, prod) used for tagging"
  type        = string
  default     = "dev"
}

variable "enable_dns_support" {
  type    = bool
  default = true
}

variable "enable_dns_hostnames" {
  type    = bool
  default = true
}

variable "tags" {
  description = "Additional common tags applied to all resources"
  type        = map(string)
  default     = {}
}