# Day 5: Flask Deployment with Terraform Provisioners

This exercise demonstrates Terraform's file and remote-exec provisioners by copying a small Flask application to an Ubuntu EC2 instance and starting it in a Python virtual environment.

> This is a learning lab. Terraform provisioners are generally a last resort; prefer user data/cloud-init, immutable images or a configuration-management/deployment tool for real workloads.

## Prerequisites

- Terraform and AWS CLI installed
- AWS credentials with permission to create EC2, VPC, subnet, route table, Internet Gateway, key pair and security group resources in us-east-1
- An SSH key pair on your machine
- A trusted public IPv4 CIDR for your administrative network

The default key paths are ~/.ssh/id_ed25519.pub and ~/.ssh/id_ed25519. Override them if your key uses another name.

## Deploy

From this directory:

```bash
terraform init
terraform fmt
terraform validate
terraform plan -var="admin_cidr=YOUR_PUBLIC_IP/32"
terraform apply -var="admin_cidr=YOUR_PUBLIC_IP/32"
```

Replace YOUR_PUBLIC_IP with your actual public IPv4 address. Do not use 0.0.0.0/0. If needed, supply custom key paths with -var="public_key_path=..." and -var="private_key_path=...".

## Verify

```bash
terraform output -raw application_url
```

Open the URL from the same public IP/CIDR allowed by the security group. The first boot and provisioner steps can take several minutes.

## Clean up

```bash
terraform destroy -var="admin_cidr=YOUR_PUBLIC_IP/32"
```

Confirm the destroy plan and verify that the lab resources have been removed. EC2 and related resources can incur AWS charges while they exist.
