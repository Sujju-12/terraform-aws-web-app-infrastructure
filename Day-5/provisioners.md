# Terraform Provisioners: file, remote-exec and local-exec

Provisioners run actions during resource creation or destruction. They are useful to understand, but Terraform recommends using them only as a last resort. Prefer cloud-init/user data, prebuilt images, configuration-management tools or application deployment systems when possible.

## 1. file provisioner

The file provisioner copies a local file to a remote resource. The connection block belongs inside the resource and is used by its provisioners.

```hcl
resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = "t3.micro"

  connection {
    type        = "ssh"
    user        = "ubuntu"
    host        = self.public_ip
    private_key = file(pathexpand(var.private_key_path))
  }

  provisioner "file" {
    source      = "${path.module}/config.txt"
    destination = "/home/ubuntu/config.txt"
  }
}
```

The instance must have network reachability, a key pair and a security-group rule that permits SSH only from a trusted administrative CIDR.

## 2. remote-exec provisioner

The remote-exec provisioner runs commands on the remote resource over SSH or WinRM.

```hcl
resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = "t3.micro"

  connection {
    type        = "ssh"
    user        = "ubuntu"
    host        = self.public_ip
    private_key = file(pathexpand(var.private_key_path))
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y nginx",
      "sudo systemctl enable --now nginx"
    ]
  }
}
```

## 3. local-exec provisioner

The local-exec provisioner runs a command on the machine where Terraform is executed. It is not a remote server command.

```hcl
resource "terraform_data" "example" {
  input = "local provisioner demonstration"

  provisioner "local-exec" {
    command = "echo Terraform created the example resource"
  }
}
```

## Operational cautions

- Provisioner failures can leave a resource created but incompletely configured.
- Provisioners may rerun when a resource is replaced.
- Do not put credentials in provisioner commands or logs.
- Do not expose SSH to 0.0.0.0/0.
- Use a dedicated, least-privilege identity and restrict the network path.
- Prefer declarative resource arguments and cloud-init/user data for initial bootstrapping.
