# Common Terraform Built-in Functions

Terraform functions help transform and inspect values in expressions. The examples below use current HCL type syntax.

## concat

Combines lists:

```hcl
variable "first" {
  type    = list(string)
  default = ["a", "b"]
}

variable "second" {
  type    = list(string)
  default = ["c", "d"]
}

output "combined" {
  value = concat(var.first, var.second)
}
```

## element and length

```hcl
variable "servers" {
  type    = list(string)
  default = ["web-a", "web-b", "web-c"]
}

output "server_count" {
  value = length(var.servers)
}

output "second_server" {
  value = element(var.servers, 1)
}
```

List indexes start at zero. For ordinary indexing, you can also use `var.servers[1]`.

## tomap and lookup

Use an object or map literal to define key/value data. `tomap` converts a compatible value to a map; the old `map()` function is not the recommended modern syntax.

```hcl
locals {
  instance_types = tomap({
    dev  = "t3.micro"
    prod = "t3.small"
  })
}

output "dev_instance_type" {
  value = lookup(local.instance_types, "dev", "t3.micro")
}
```

The third argument to `lookup` is the fallback value if the key is not present.

## join

Joins a list of strings:

```hcl
variable "regions" {
  type    = list(string)
  default = ["us-east-1", "us-west-2"]
}

output "region_list" {
  value = join(", ", var.regions)
}
```

See the official Terraform language function reference for the complete list and exact behavior of each function.
