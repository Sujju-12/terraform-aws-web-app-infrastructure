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

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

variable "subnet_id" {
  description = "Existing subnet ID in the selected AWS region"
  type        = string
}

module "ec2_instance" {
  source             = "./modules/ec2_instance"
  ami_value          = data.aws_ami.ubuntu.id
  instance_type_value = "t2.micro"
  subnet_id_value    = var.subnet_id
}
