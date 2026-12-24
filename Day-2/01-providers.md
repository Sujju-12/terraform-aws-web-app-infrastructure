# Terraform Providers

A provider is a plugin that lets Terraform interact with an external API, such as AWS, Azure, Kubernetes or GitHub. A provider supplies resource types and data sources.

## Declare and configure a provider

The required provider source and version belong in the terraform block. Provider settings such as region belong in a provider block.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = "t2.micro"
}
```

AWS credentials should come from the standard AWS credential chain (for example, an AWS CLI profile, an assumed role or an instance role). Do not hardcode access keys in Terraform.

## Provider configuration and modules

Configure providers in the root module. Child modules normally inherit the default provider configuration from the root module; they should declare their provider requirements but should not create their own provider configuration blocks.

When a child module needs a non-default provider configuration, pass it explicitly:

```hcl
provider "aws" {
  alias  = "west"
  region = "us-west-2"
}

module "example" {
  source = "./modules/example"

  providers = {
    aws = aws.west
  }
}
```

Provider aliases are useful when one configuration manages multiple regions or accounts. See the multiple-region example for a complete pattern.
