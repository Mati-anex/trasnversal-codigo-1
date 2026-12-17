output "prefijo_recursos" {
  description = "Nombre normalizado construido con funciones de Terraform."
  value       = local.prefijo
}

output "region" {
  value = data.aws_region.actual.name
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "subredes_publicas" {
  value = module.vpc.public_subnets
}

output "instancias_ec2" {
  value = module.servidor.ids
}

output "ips_publicas_ec2" {
  value = module.servidor.ips_publicas
}

output "url_aplicacion" {
  description = "URL del ALB o dirección IP de la instancia."
  value = var.crear_alb ? "http://${aws_lb.web[0].dns_name}" : "http://${module.servidor.ips_publicas[0]}"
}

output "endpoint_rds" {
  value     = var.crear_rds ? aws_db_instance.mysql[0].address : "RDS desactivado"
  sensitive = false
}

output "password_rds" {
  value     = var.crear_rds ? random_password.db[0].result : null
  sensitive = true
}

output "resumen" {
  description = "Resumen de despliegue serializado en JSON."
  value = jsonencode({
    ambiente    = upper(local.ambiente)
    region      = data.aws_region.actual.name
    zonas       = local.zonas
    servidores  = local.cantidad_final
    tipo        = var.tipo_instancia
    alb         = var.crear_alb
    rds         = var.crear_rds
    integrantes = local.integrantes_texto
  })
}
