# Conditional Expressions

A Terraform conditional expression selects one of two values:

```hcl
condition ? true_value : false_value
```

The condition must evaluate to a boolean. Both result values should have compatible types.

## Conditional resource creation

```hcl
variable "create_instance" {
  description = "Whether to create the example EC2 instance"
  type        = bool
  default     = false
}

resource "aws_instance" "example" {
  count         = var.create_instance ? 1 : 0
  ami           = var.ami_id
  instance_type = "t2.micro"
}
```

When the variable is false, Terraform creates zero instances. When it is true, Terraform creates one instance.

## Select a value by environment

```hcl
variable "environment" {
  type    = string
  default = "development"

  validation {
    condition     = contains(["development", "production"], var.environment)
    error_message = "environment must be development or production."
  }
}

variable "development_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "production_subnet_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

locals {
  selected_subnet_cidr = var.environment == "production" ? var.production_subnet_cidr : var.development_subnet_cidr
}
```

## Conditional configuration and security

Avoid examples that open SSH to `0.0.0.0/0`. If SSH is required for a lab, restrict it to a trusted administrative CIDR and prefer Systems Manager Session Manager for AWS instances.

A conditional expression is a value expression; use `count` or `for_each` when you need to conditionally create whole resources.
