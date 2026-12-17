output "alb_estatico_dns" {
  description = "DNS publico del sitio estatico"
  value = aws_lb.web["estatico"].dns_name
}
output "alb_backend_dns" {
  description = "DNS publico de los backends Docker"
  value = aws_lb.web["backend"].dns_name
}
output "backend_ids" {
  description = "IDs de instancias Docker"
  value = module.servidores_backend.ids
}
output "rds_endpoint" {
  description = "Endpoint de RDS"
  value = aws_db_instance.mysql.endpoint
}
output "rds_username" {
  description = "Usuario RDS, tambien disponible despues de restauracion"
  value = aws_db_instance.mysql.username
}
output "rds_password" {
  description = "Contrasena actual configurada en RDS (no compartir ni capturar)"
  value = random_password.mysql.result
  sensitive = true
}
output "region_elegida" {
  description = "Region del despliegue"
  value = data.aws_region.current.region
}
output "nombre_base" {
  description = "Prefijo normalizado"
  value = local.nombre_base
}
output "ambiente" {
  description = "Ambiente en mayusculas"
  value = upper(var.environment)
}
output "cantidad_backends" {
  description = "Backends segun ambiente"
  value = local.backend_count
}
output "nat_gateway" {
  description = "NAT habilitado solo en prod"
  value = local.es_prod ? "NAT habilitado en prod" : "NAT deshabilitado en dev/qa"
}
output "snapshot_final_id" {
  description = "Identificador de snapshot esperado si se conserva la base, anotar antes de destroy"
  value = aws_db_instance.mysql.skip_final_snapshot ? "No se crea snapshot final" : "${local.nombre_base}-final-${random_id.snapshot.hex}"
}
output "red_cidr" {
  description = "CIDR configurado"
  value = var.vpc_cidr
}
output "subredes_publicas_calculadas" {
  value = local.subredes_publicas
}
output "subredes_datos_calculadas" {
  value = var.crear_subred_datos ? local.subredes_datos : []
}
