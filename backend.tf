terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Do NOT hardcode values here — backend blocks can't use variables.
  # Real values come from backend.hcl via: terraform init -backend-config=backend.hcl
  backend "s3" {
    bucket  = ""
    key     = "vpc/terraform.tfstate"
    region  = ""
    encrypt = true
  }
}