# Create this bucket before running terraform init. Replace the placeholder with a globally unique bucket you own.
terraform {
  backend "s3" {
    bucket       = "REPLACE_WITH_YOUR_UNIQUE_TERRAFORM_STATE_BUCKET"
    key          = "terraform-state/day-4/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
