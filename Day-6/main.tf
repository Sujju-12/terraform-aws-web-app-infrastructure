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

variable "instance_type_by_workspace" {
  description = "EC2 instance type selected by Terraform workspace"
  type        = map(string)
  default = {
    dev   = "t3.micro"
    stage = "t3.medium"
    prod  = "t3.large"
  }
}

module "ec2_instance" {
  source        = "./modules/ec2_instance"
  ami           = data.aws_ami.ubuntu.id
  instance_type = lookup(var.instance_type_by_workspace, terraform.workspace, "t3.micro")
}

output "instance_id" {
  description = "ID of the EC2 instance created in the current workspace"
  value       = module.ec2_instance.instance_id
}
