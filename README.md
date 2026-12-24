# AWS Web Application Infrastructure Provisioning with Terraform

A hands-on Infrastructure as Code project that provisions an AWS network, two EC2 web servers and an internet-facing Application Load Balancer using Terraform. The EC2 instances install Apache and publish a simple web page through EC2 user data.

This repository also contains focused Terraform exercises covering providers, variables, modules, state, remote backends, provisioners, workspaces and Vault integration.

> **Project scope:** The main deployable AWS example is in `Day-2/PROJECT-vpc-with-ec2/`. It is a learning/portfolio lab, not a production-hardened reference architecture. The application servers are in public subnets. See the limitations and security notes below.

## Main project: highly available web tier across two Availability Zones

### Architecture

```text
                         Internet
                            |
                    Internet Gateway
                            |
                 Public route table (0.0.0.0/0)
                     /              \
                    /                \
          Public subnet A       Public subnet B
          us-east-1a            us-east-1b
                |                     |
          EC2 web server 1       EC2 web server 2
          Apache + user data     Apache + user data
                \                     /
                 \                   /
               Application Load Balancer
                 HTTP listener :80
                         |
                  Target group :80
                         |
                  Health checks /
                  traffic routing

          VPC CIDR: 10.0.0.0/16
```

### AWS resources provisioned

| Resource | Purpose |
| --- | --- |
| VPC | Isolated network with CIDR `10.0.0.0/16` |
| Two public subnets | Place web instances in separate Availability Zones |
| Internet Gateway | Internet connectivity for public subnets |
| Public route table | Routes internet-bound traffic to the Internet Gateway |
| Security groups | Permit HTTP to the ALB and HTTP from the ALB to instances |
| Two EC2 instances | Host Apache web pages |
| EC2 user data | Install and start Apache during instance launch |
| Application Load Balancer | Expose one DNS endpoint and distribute requests |
| Target group and listener | Register instances and forward HTTP requests |
| Terraform outputs | Print the ALB DNS name and EC2 instance IDs |

The AMI is selected dynamically from Canonical's Ubuntu 22.04 images in the configured AWS region. The web instances accept HTTP only from the ALB security group. No SSH ingress rule is created by this example.

## Repository structure

```text
.
├── Day-1/
│   ├── Terraform fundamentals and AWS setup
│   └── PROJECT-ec2-instance-creation/
├── Day-2/
│   ├── Provider, variable and expression exercises
│   └── PROJECT-vpc-with-ec2/
│       ├── main.tf
│       ├── provider.tf
│       ├── variables.tf
│       ├── userdata.sh
│       └── userdata1.sh
├── Day-3/
│   └── Reusable EC2 module exercises
├── Day-4/
│   └── Terraform state and S3 backend exercise
├── Day-5/
│   └── Flask deployment using file and remote-exec provisioners
├── Day-6/
│   └── Workspace-based instance type selection
├── Day-7/
│   └── Terraform security and Vault learning exercises
└── README.md
```

## Deploy the main AWS project

### Prerequisites

- Terraform CLI installed
- AWS CLI installed and configured
- An AWS account with permission to create VPC, EC2, security groups, load balancers and related resources
- An AWS region supporting the selected instance type and the two Availability Zones used in the configuration

Configure credentials using an AWS profile or environment variables. Do not commit access keys to this repository.

### 1. Configure AWS credentials

For example:

```bash
aws configure
aws sts get-caller-identity
```

### 2. Move into the project directory

```bash
cd Day-2/PROJECT-vpc-with-ec2
```

### 3. Initialise Terraform

```bash
terraform init
```

### 4. Format and validate the configuration

```bash
terraform fmt -recursive
terraform validate
```

### 5. Review the execution plan

```bash
terraform plan
```

Review the resources and estimated charges before proceeding.

### 6. Provision the infrastructure

```bash
terraform apply
```

Review the plan and type `yes` when prompted.

### 7. Get the application endpoint

```bash
terraform output
terraform output -raw load_balancer_dns_name
```

Open the returned DNS name in a browser using HTTP. Allow a few minutes for EC2 user data to install Apache and for the ALB health checks to mark the targets healthy.

### 8. Verify the deployment

```bash
aws elbv2 describe-target-health \
  --target-group-arn <target-group-arn>
```

You can also inspect the EC2 instances, target group and ALB in the AWS console. Confirm both targets become healthy and the ALB endpoint serves the web page.

### 9. Destroy the lab when finished

```bash
terraform destroy
```

Confirm that the resources created by this Terraform configuration have been removed. Check the AWS console and billing dashboard for any remaining billable resources.

## Additional Terraform exercises

These are separate learning examples; they are not all part of the main ALB deployment.

- **Day 1:** Terraform fundamentals, provider setup and EC2 provisioning.
- **Day 3:** Module structure, inputs and outputs for EC2.
- **Day 4:** State concepts and an S3 backend/DynamoDB locking example. The backend configuration is a separate exercise and is not automatically used by the main Day 2 project.
- **Day 5:** A small Flask application deployed to EC2 using file and remote-exec provisioners. This demonstrates provisioner mechanics; provisioners are generally a last resort compared with immutable images or configuration-management tools.
- **Day 6:** Workspace-based configuration and instance type selection.
- **Day 7:** Terraform security concepts and a Vault integration example.

## Security and production-readiness notes

This project is intentionally small and educational. Before using a similar design in a real environment:

- Move application instances into private subnets and use a controlled egress path such as NAT where required.
- Add HTTPS with an ACM certificate and an HTTPS ALB listener; redirect HTTP to HTTPS.
- Use Systems Manager Session Manager or a tightly restricted administrative path instead of public SSH.
- Use least-privilege IAM roles and avoid embedding secrets in user data or Terraform state.
- Add remote state with encryption, versioning and appropriate access controls. Protect state because it can contain sensitive values.
- Consider an Auto Scaling Group instead of managing fixed EC2 instances individually.
- Add CloudWatch metrics, logs, alarms and operational runbooks.
- Pin and review provider versions, validate changes and use a controlled deployment pipeline.

The Day 5 provisioner example uses SSH and a local private-key file as a learning demonstration. Do not reuse that approach unchanged in production.

## Cost awareness

The main project creates two EC2 instances and an Application Load Balancer. These resources can incur charges while running. The ALB is billed for uptime and capacity units; EC2 and EBS charges also apply. Destroy the lab after testing and verify that no resources remain.

Check current prices in the [AWS Pricing Calculator](https://calculator.aws/).

## Interview explanation

**Short explanation:**

"I used Terraform to provision an AWS web application environment. The configuration creates a VPC with two public subnets across separate Availability Zones, an Internet Gateway and public routing. It provisions two EC2 instances and uses EC2 user data to install Apache and configure a simple web page. I then created an Application Load Balancer, target group and HTTP listener to distribute requests across the instances. I used security groups to allow HTTP from the internet to the ALB and from the ALB to the EC2 instances. I used Terraform outputs to retrieve the ALB DNS endpoint and verified the target health and application response. I can tear down the environment using Terraform destroy."

**Be ready to explain:**

1. Why the ALB needs subnets in at least two Availability Zones.
2. How the Internet Gateway and route table provide internet connectivity to the public subnets.
3. Why the EC2 security group references the ALB security group rather than allowing HTTP from everywhere.
4. How EC2 user data installs and starts Apache.
5. How the ALB health check determines whether a target can receive traffic.
6. What Terraform state stores and why it must be protected.
7. What happens during `terraform plan`, `apply` and `destroy`.
8. What you would change to move this learning architecture closer to production.

## Resume project title

**AWS Infrastructure Provisioning and Web Application Deployment Using Terraform**

Use this as a resume project only after you have personally run the updated configuration, verified the ALB endpoint and target health, and destroyed the test infrastructure. Describe only the Terraform features you can demonstrate and explain.
