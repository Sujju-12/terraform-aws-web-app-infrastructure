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
  description = "Existing subnet ID in us-east-1 where the EC2 instance will be launched"
  type        = string
}

resource "aws_instance" "state_demo" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  subnet_id     = var.subnet_id

  tags = {
    Name = "terraform-state-demo"
  }
}

output "instance_id" {
  description = "ID of the EC2 instance created for the state exercise"
  value       = aws_instance.state_demo.id
}
