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

## 3. State migration safety

Before moving state or changing a backend:

- Take a secure backup of the current state.
- Confirm the destination backend and access permissions.
- Coordinate with other operators so no concurrent Terraform run is active.
- Follow the backend migration prompts and verify the state after migration.
- Run terraform plan and investigate unexpected changes.

Never edit the state JSON manually unless following a documented recovery procedure.

## Reference

Video reference: https://youtu.be/-4IMy5ihiiU
