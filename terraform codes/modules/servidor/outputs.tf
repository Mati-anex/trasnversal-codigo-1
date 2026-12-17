output "ids" {
  description = "IDs de las instancias EC2 creadas"
  value       = aws_instance.servidor[*].id
}
output "public_ips" {
  description = "IPs publicas de las instancias"
  value       = aws_instance.servidor[*].public_ip
}
