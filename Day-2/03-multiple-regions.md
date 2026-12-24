# Configure AWS Providers for Multiple Regions

Use provider aliases when one Terraform configuration needs to manage resources in more than one AWS region. The alias is an identifier for the provider configuration; it is not the region name itself.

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
  alias  = "use1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "usw2"
  region = "us-west-2"
}

data "aws_ami" "ubuntu_use1" {
  provider    = aws.use1
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

data "aws_ami" "ubuntu_usw2" {
  provider    = aws.usw2
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_instance" "east" {
  provider      = aws.use1
  ami           = data.aws_ami.ubuntu_use1.id
  instance_type = "t2.micro"
}

resource "aws_instance" "west" {
  provider      = aws.usw2
  ami           = data.aws_ami.ubuntu_usw2.id
  instance_type = "t2.micro"
}
```

Each region has its own AMI IDs. Do not copy an AMI ID from one region and assume it exists in another. The AWS provider uses the credential chain configured for the current execution environment.
