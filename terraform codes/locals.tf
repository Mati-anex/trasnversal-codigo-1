locals {
  es_prod = var.environment == "prod"

  config = {
    dev  = { backends = 2, tipo = "t3.micro", zonas = 2, backups = 1 }
    qa   = { backends = 3, tipo = "t3.micro", zonas = 2, backups = 3 }
    prod = { backends = 4, tipo = "t3.small", zonas = 3, backups = 7 }
  }
  config_actual  = lookup(local.config, var.environment, local.config.dev)
  backend_count  = lookup(local.config_actual, "backends", 2)
  instance_type  = lookup(local.config_actual, "tipo", "t3.micro")
  backup_days    = lookup(local.config_actual, "backups", 1)

  nombre_base    = lower(replace(format("%s-%s-%s", trimspace(var.empresa), trimspace(var.proyecto), var.environment), " ", "-"))
  integrantes_titulo = [for integrante in var.integrantes : title(trimspace(integrante))]
  tags_comunes = merge({
    Environment = upper(var.environment)
    Owner       = join(" - ", local.integrantes_titulo)
    Project     = var.proyecto
    Asignatura  = "AUY1103"
  }, { ManagedBy = "Terraform" })

  alb_tipos = { estatico = "estatico", backend = "backend" }

  zonas_usadas = min(var.cantidad_zonas, lookup(local.config_actual, "zonas", 2))
  azs = slice(data.aws_availability_zones.available.names, 0, local.zonas_usadas)

  subredes_publicas = [for indice, zona in local.azs : cidrsubnet(var.vpc_cidr, 8, indice + 1)]
  subredes_datos    = var.crear_subred_datos ? [for indice, zona in local.azs : cidrsubnet(var.vpc_cidr, 8, indice + 11)] : []

  reglas_base = [
    { nombre = "ssh-estudiante", puerto = 22, ambientes = ["dev"] },
    { nombre = "http-publico", puerto = 80, ambientes = ["dev", "qa", "prod"] }
  ]
  reglas_admin = [for regla in local.reglas_base : regla if regla.puerto == 22 && contains(regla.ambientes, var.environment)]
  puertos_http = distinct([for regla in local.reglas_base : regla.puerto if regla.puerto == 80 && contains(regla.ambientes, var.environment)])
  resumen_reglas = concat(local.reglas_admin, [for p in local.puertos_http : { nombre = "http", puerto = p, ambientes = [var.environment] }])
  nombres_reglas = flatten([for regla in local.resumen_reglas : [regla.nombre]])
  total_reglas   = length(local.nombres_reglas)
  nombre_datos   = coalesce(try(var.proyecto, null), "plataforma")
}
