locals {
  ambiente = lower(trimspace(var.environment))
  es_qa    = local.ambiente == "qa"

  # Matriz de configuración por ambiente. lookup() selecciona la configuración.
  configuraciones = {
    dev = {
      servidores = 1
      backup     = 1
    }
    qa = {
      servidores = 2
      backup     = 3
    }
  }
  cfg = lookup(local.configuraciones, local.ambiente, local.configuraciones.dev)

  # Funciones de cadenas para normalizar nombres.
  empresa_slug  = lower(replace(trimspace(var.empresa), " ", "-"))
  proyecto_slug = lower(replace(trimspace(var.proyecto), " ", "-"))
  prefijo       = format("%s-%s-%s", local.empresa_slug, local.proyecto_slug, local.ambiente)

  integrantes_texto = join(", ", [for nombre in var.integrantes : title(lower(trimspace(nombre)))])

  tags_comunes = {
    Environment = upper(local.ambiente)
    Project     = title(replace(local.proyecto_slug, "-", " "))
    Owner       = local.integrantes_texto
    ManagedBy   = "Terraform"
    Course      = "AUY1103"
  }

  # Se consultan zonas disponibles y se crean dos subredes públicas.
  zonas = slice(sort(data.aws_availability_zones.disponibles.names), 0, 2)
  subredes_publicas = [
    for indice, zona in local.zonas : cidrsubnet(var.vpc_cidr, 8, indice)
  ]

  cantidad_final = min(var.cantidad_servidores, local.cfg.servidores)
  nombre_alb     = substr("${local.prefijo}-alb", 0, 32)
}
