output "ids" {
  description = "IDs de las instancias EC2."
  value       = aws_instance.this[*].id
}

output "ips_publicas" {
  description = "Direcciones IPv4 públicas."
  value       = aws_instance.this[*].public_ip
}

output "ips_privadas" {
  description = "Direcciones IPv4 privadas."
  value       = aws_instance.this[*].private_ip
}
