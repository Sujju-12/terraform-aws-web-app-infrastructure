output "public_ip_address" {
  description = "Public IP address of the EC2 instance, if assigned"
  value       = aws_instance.example.public_ip
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.example.id
}
