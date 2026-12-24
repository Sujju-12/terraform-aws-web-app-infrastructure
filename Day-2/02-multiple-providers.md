# Using Multiple Providers

A Terraform root module can use multiple providers, such as AWS and Azure. Declare each provider source in `required_providers`, then configure each provider. Use the credential mechanisms supported by each provider; do not put client secrets or access keys directly in the configuration.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

provider "azurerm" {
  features {}
  # Authenticate using Azure CLI, workload identity or an approved
  # environment-based/service-principal credential flow.
}

resource "aws_instance" "example" {
  ami           = var.aws_ami_id
  instance_type = "t2.micro"
}

# Example Azure resource. Supply the required variables and Azure access.
resource "azurerm_resource_group" "example" {
  name     = "terraform-demo-rg"
  location = "East US"
}
```

A multi-provider configuration needs valid credentials and permissions for every provider. Validate each provider's current resource arguments against its official documentation before using an example in a real deployment.
