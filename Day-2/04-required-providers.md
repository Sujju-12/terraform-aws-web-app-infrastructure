# Required Providers

The required_providers block declares the provider source address and version constraint for a Terraform module. Provider configuration (such as the AWS region) is a separate provider block.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.0, < 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
```

Terraform records selected provider versions in the file .terraform.lock.hcl. Commit this lock file for a root configuration so teammates and CI use consistent provider selections. Review provider upgrades rather than blindly accepting them.
