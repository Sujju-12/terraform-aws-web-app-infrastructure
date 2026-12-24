terraform {
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.0"
    }
  }
}

variable "vault_address" {
  description = "URL of the Vault server, for example https://vault.example.com:8200"
  type        = string
}

variable "vault_role_id" {
  description = "Vault AppRole role ID"
  type        = string
  sensitive   = true
}

variable "vault_secret_id" {
  description = "Vault AppRole secret ID"
  type        = string
  sensitive   = true
}

provider "vault" {
  address = var.vault_address

  auth_login {
    path = "auth/approle/login"

    parameters = {
      role_id   = var.vault_role_id
      secret_id = var.vault_secret_id
    }
  }
}

# Reading secrets through Terraform can place their values in state.
# Prefer runtime workload identity where possible.
data "vault_kv_secret_v2" "example" {
  mount = "secret"
  name  = "test-secret"
}

output "secret_keys" {
  description = "Names of keys available in the example Vault secret (not their values)"
  value       = keys(data.vault_kv_secret_v2.example.data)
}
