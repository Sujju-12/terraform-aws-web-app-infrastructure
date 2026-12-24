# Terraform Resource Import, Migration and Drift Detection

This directory introduces three related Terraform operations:

- **Import:** bring an existing resource under Terraform management.
- **Migration:** move resource management between Terraform configurations or state locations while preserving the real infrastructure.
- **Drift detection:** identify differences between the configuration/state and the real infrastructure.

## 1. Detect drift

From a Terraform working directory that has already been initialized and has valid state:

```bash
terraform plan -refresh-only
```

Review the proposed state refresh. To update state to reflect the observed infrastructure after review:

```bash
terraform apply -refresh-only
```

A normal terraform plan also refreshes managed resources and reports configuration changes. Do not blindly apply a plan that proposes replacing or deleting important resources.

## 2. Import an existing resource

For a resource that exists in AWS but is not yet tracked in the current state:

1. Add a matching resource block to the Terraform configuration.
2. Use the resource's import ID from the provider documentation.
3. Import it into the matching Terraform address.

Example for an existing EC2 instance:

```hcl
import {
  to = aws_instance.imported
  id = "i-0123456789abcdef0"
}
```

Then run:

```bash
terraform plan
terraform apply
```

The example ID is a placeholder. Replace it with an instance ID from your own account and region. Review and complete the resource configuration so that future plans do not unintentionally modify the imported instance.

## 3. Migrate local state to a remote backend

When changing a configuration from local state to a remote backend, first back up the state and configure the destination backend. Then run:

```bash
terraform init -migrate-state
```

Read the prompts carefully and confirm that Terraform is migrating the intended state. Do not run two Terraform operations against the same state concurrently.

For moving a resource address between modules or renaming a resource without recreating the real infrastructure, use a moved block where possible:

```hcl
moved {
  from = aws_instance.old_name
  to   = module.web.aws_instance.server
}
```

Use terraform state mv only when a documented state operation is needed and you have a secure backup.

## 4. State migration safety

- Take a secure backup of the current state.
- Confirm the destination backend and access permissions.
- Coordinate with other operators so no concurrent Terraform run is active.
- Verify the state after migration.
- Run terraform plan and investigate unexpected changes.

Never edit the state JSON manually as a normal workflow.

## Reference

Video reference: https://youtu.be/-4IMy5ihiiU
