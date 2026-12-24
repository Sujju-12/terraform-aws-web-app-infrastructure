# Terraform tfvars

Terraform variable definition files let you supply values for input variables without editing the main configuration. Files named terraform.tfvars or *.auto.tfvars are automatically loaded; other files can be selected with -var-file.

## Example

Declare variables:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "environment" {
  type = string
}
```

Create a non-sensitive dev.tfvars file:

```hcl
instance_type = "t3.micro"
environment   = "dev"
```

Run Terraform with that file:

```bash
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

## Security

A tfvars file is **not** a secret manager. Do not store passwords, access keys, tokens or private keys in a tracked tfvars file. A variable marked sensitive = true is redacted from normal CLI output, but its value may still be stored in Terraform state.

For secrets, use an approved secret-management system or short-lived workload credentials. If you must use a local untracked variable file for a temporary lab, add it to .gitignore and protect it with appropriate filesystem permissions.
