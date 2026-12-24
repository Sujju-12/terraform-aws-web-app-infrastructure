# Securing Terraform Workflows

Terraform security is about protecting credentials, state, plans, provider access and the infrastructure being managed.

## 1. Do not put credentials in Terraform files

Avoid hardcoding AWS access keys, Vault tokens, passwords or private keys in .tf or .tfvars files. Prefer short-lived credentials through AWS IAM Identity Center, assumed IAM roles, workload identity or your CI/CD platform's OIDC integration.

For local AWS development, configure a named AWS CLI profile and select it through standard AWS SDK environment variables or provider configuration. Never commit credential files.

## 2. Mark sensitive values correctly

The sensitive argument redacts values from normal CLI output. It does **not** encrypt or remove the value from Terraform state.

```hcl
variable "database_password" {
  description = "Password supplied by an approved secret-management workflow"
  type        = string
  sensitive   = true
}

output "database_password" {
  value     = var.database_password
  sensitive = true
}
```

Avoid outputting secrets unless there is a specific, controlled requirement. Anyone with access to the state may be able to read sensitive values.

## 3. Protect Terraform state

- Store shared state in a secured remote backend.
- Enable encryption at rest and block public access to the state bucket.
- Restrict state access using least-privilege IAM policies.
- Enable versioning and appropriate recovery controls on the state bucket.
- Treat state files and saved plan files as sensitive artifacts.
- Never commit terraform.tfstate, *.tfstate.backup or saved plan files.

## 4. Use a secret manager

Use services such as AWS Secrets Manager, AWS Systems Manager Parameter Store or HashiCorp Vault to manage application secrets. Give Terraform and workloads only the minimum access they require.

Be aware that reading a secret into Terraform can place its value in state. Where possible, let the application retrieve runtime secrets directly using an IAM role rather than passing secret values through Terraform.

## 5. Validate and scan infrastructure code

Run formatting and validation before planning:

```bash
terraform fmt -recursive
terraform init -backend=false
terraform validate
```

Use policy and misconfiguration scanners such as Checkov or tfsec in CI. Review the plan before applying it, and use approval gates for production changes.

## 6. Use least privilege and secure access

- Prefer IAM roles and temporary credentials over long-lived access keys.
- Restrict network access; never expose SSH or administrative ports to the entire internet.
- Pin provider versions and review provider upgrades.
- Protect the repository and CI/CD secrets.
- Separate environments and state files.
- Audit changes and retain deployment logs.

## Important correction

Terraform has no built-in terraform encrypt command. Encryption is configured through the backend and storage service. Marking a variable as sensitive also does not encrypt its value in state.
