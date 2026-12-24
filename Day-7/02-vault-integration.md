# HashiCorp Vault AppRole Integration with Terraform

This is a learning exercise for authenticating Terraform to Vault using AppRole and reading a KV v2 secret. Do not expose a development Vault server to the internet.

## 1. Start a local development server

For a local-only learning exercise, run Vault dev mode bound to loopback:

```bash
vault server -dev
```

Vault prints a development root token. Keep it local and do not reuse it in production. Dev mode is for testing only: it uses in-memory storage and is not a production deployment.

In another terminal, configure the local CLI:

```bash
export VAULT_ADDR="http://127.0.0.1:8200"
export VAULT_TOKEN="<dev-token-printed-by-vault>"
vault status
```

## 2. Enable KV v2 and AppRole

```bash
vault secrets enable -path=secret kv-v2
vault auth enable approle
```

Create a test secret:

```bash
vault kv put secret/test-secret message="hello-from-vault"
```

## 3. Create a least-privilege policy

The policy below grants read access only to the example secret. Do not use a wildcard policy such as `path "*"` for a Terraform role.

```hcl
path "secret/data/test-secret" {
  capabilities = ["read"]
}
```

Save it as `terraform-read.hcl` and apply it:

```bash
vault policy write terraform-read terraform-read.hcl
```

## 4. Create an AppRole

```bash
vault write auth/approle/role/terraform \
  token_policies="terraform-read" \
  token_ttl="20m" \
  token_max_ttl="30m" \
  secret_id_ttl="10m" \
  secret_id_num_uses=1
```

Retrieve the role ID and generate a secret ID:

```bash
vault read auth/approle/role/terraform/role-id
vault write -f auth/approle/role/terraform/secret-id
```

Treat the secret ID as a credential. Do not commit it, paste it into source code or store it in a public CI log.

## 5. Supply Terraform variables securely

The accompanying `main.tf` expects the Vault address, role ID and secret ID as input variables. Supply them through a secure local environment or secret store. For a local lab, environment variables can be used:

```bash
export TF_VAR_vault_address="$VAULT_ADDR"
export TF_VAR_vault_role_id="<role-id>"
export TF_VAR_vault_secret_id="<secret-id>"
terraform init
terraform plan
```

Do not save these values in a tracked `terraform.tfvars` file. Even when marked sensitive, values read by Terraform can be present in state.

## 6. Production considerations

- Use a production Vault deployment with TLS, durable storage, access controls and audit logging.
- Do not run Vault dev mode in a production environment.
- Use short-lived AppRole credentials or an appropriate workload identity method.
- Scope policies to the exact secret paths and capabilities required.
- Prefer applications retrieving secrets at runtime rather than Terraform reading secret values into state.
