# EC2 Instance Creation with Terraform

This exercise provisions one small Ubuntu EC2 instance in the configured AWS region. The AMI is selected dynamically from Canonical's Ubuntu 22.04 images so the example does not depend on an AMI ID copied from another region.

## Run the exercise

From this directory:

```bash
aws sts get-caller-identity
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

Review the plan before confirming the apply operation.

## Verify

```bash
terraform output
aws ec2 describe-instances --filters "Name=tag:Name,Values=terraform-day1-ec2"
```

The instance is not configured with a public IP, key pair or inbound security-group rule in this minimal example. It is intended to demonstrate resource creation and Terraform state, not remote login.

## Clean up

```bash
terraform destroy
```

Confirm the destroy plan before approving it. Check the AWS console for any resources you created separately.
