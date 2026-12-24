# Configure Terraform to access AWS

Terraform's AWS provider uses the standard AWS SDK credential chain. Do not create long-lived IAM user access keys just for a local Terraform exercise if you can use a safer option.

## Recommended local options

- Use AWS IAM Identity Center (SSO) for human access.
- Use an assumed IAM role or temporary credentials where your organisation provides them.
- Use an instance or workload role when Terraform runs on an AWS workload.
- Use OIDC-based role assumption when Terraform runs in a supported CI/CD platform.

## Example: AWS CLI profile

Install the AWS CLI, then configure an IAM Identity Center profile:

```bash
aws configure sso
aws sso login --profile dev
aws sts get-caller-identity --profile dev
```

Run Terraform with the profile selected:

```bash
export AWS_PROFILE=dev
export AWS_REGION=us-east-1
terraform init
terraform plan
```

If you use a different approved credential method, follow your organisation's access process. Grant only the permissions required by the resources in the configuration.

## Security reminders

- Never paste AWS access keys into Terraform files.
- Never commit credentials, private keys, local state or saved plan files.
- Do not attach AdministratorAccess for convenience.
- Use temporary credentials and least-privilege IAM policies wherever possible.
