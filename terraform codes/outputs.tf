output "instance_id" {
  description = "ID de la instancia EC2 creada."
  value       = module.web_server.id
}

output "public_ip" {
  description = "IP pública para probar el servidor."
  value       = module.web_server.public_ip
}

output "website_url" {
  description = "URL HTTP de la página de prueba."
  value       = "http://${module.web_server.public_ip}"
}

output "security_group_id" {
  description = "ID del grupo de seguridad creado."
  value       = aws_security_group.web.id
}

output "ami_id" {
  description = "AMI seleccionada automáticamente mediante data source."
  value       = data.aws_ami.amazon_linux.id
}
