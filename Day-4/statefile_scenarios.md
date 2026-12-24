# Terraform State and Remote Backends

Terraform state maps the resources in your configuration to real infrastructure objects. It stores resource identifiers, attributes, dependency information and metadata that Terraform uses when it creates plans and performs updates.

## Why state matters

- **Resource tracking:** Terraform uses state to identify the infrastructure objects it manages.
- **Plan calculation:** Terraform compares configuration, state and refreshed provider data to determine proposed changes.
- **Metadata:** State records identifiers and relationships needed to manage resources.
- **Coordination:** A backend with locking can prevent concurrent operations against the same state.

State is not merely a cache. Treat it as sensitive because provider resources may expose passwords, tokens or other sensitive values in state.

## Why not commit state to Git?

Committing state to a source repository can expose sensitive information and create unsafe concurrent workflows. Keep state out of version control. Add state files, backups and saved plan files to .gitignore.

## S3 remote backend

Create the S3 bucket separately before initializing the Terraform configuration that uses it. The backend cannot create its own bucket because Terraform initializes the backend before it creates managed resources.

Example backend configuration:

```hcl
terraform {
  backend "s3" {
    bucket       = "REPLACE_WITH_YOUR_UNIQUE_STATE_BUCKET"
    key          = "team/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

For new configurations, S3 native state locking uses `use_lockfile = true`. The older DynamoDB-based locking configuration is a legacy approach and is deprecated in newer Terraform releases. Do not configure both approaches in a new learning example.

## Recommended bucket controls

- Block all public access.
- Enable bucket versioning to support recovery.
- Restrict access to the Terraform role and approved operators.
- Enable server-side encryption.
- Use least-privilege IAM permissions.
- Consider access logging and organisation-specific retention controls.

## Initialize or migrate a backend

After creating the bucket and updating the backend settings:

```bash
terraform init
```

If Terraform detects an existing local state and you are intentionally migrating it to the new backend, review the migration prompt carefully. Back up the state first and ensure no other Terraform operation is running.

## State safety commands

```bash
terraform state list
terraform state show aws_instance.example
terraform plan
```

Never edit the state JSON manually as a normal workflow. Use the Terraform state commands and documented recovery procedures.
