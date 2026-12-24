# Standalone variables demonstration.
# Run Terraform from a dedicated copy of this example, not from the
# Day-2/PROJECT-vpc-with-ec2 directory.

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Ubuntu AMI ID available in the configured AWS region"
  type        = string
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "example_instance" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = "terraform-variables-demo"
  }
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.example_instance.id
}
