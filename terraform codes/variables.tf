variable "environment" {
  description = "Ambiente que se desplegará."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "qa"], lower(trimspace(var.environment)))
    error_message = "En Learner Lab esta versión admite dev o qa."
  }
}

variable "region" {
  description = "Región habilitada en el Learner Lab."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = contains(["us-east-1", "us-west-2"], var.region)
    error_message = "Usa us-east-1 o us-west-2, según las regiones habilitadas en tu laboratorio."
  }
}

variable "empresa" {
  description = "Nombre de la empresa para construir etiquetas."
  type        = string
  default     = "Duoc Cloud"

  validation {
    condition     = can(regex("^[A-Za-z0-9 ]{2,25}$", var.empresa))
    error_message = "Usa entre 2 y 25 caracteres: letras, números o espacios."
  }
}

variable "proyecto" {
  description = "Nombre del proyecto."
  type        = string
  default     = "Plataforma Web"
}

variable "integrantes" {
  description = "Lista de integrantes."
  type        = list(string)
  default     = ["Estudiante"]

  validation {
    condition     = length(var.integrantes) >= 1 && length(var.integrantes) <= 3
    error_message = "Indica entre 1 y 3 integrantes."
  }
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC."
  type        = string
  default     = "10.30.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && try(tonumber(split("/", var.vpc_cidr)[1]) >= 16 && tonumber(split("/", var.vpc_cidr)[1]) <= 20, false)
    error_message = "Indica un CIDR IPv4 válido con prefijo entre /16 y /20."
  }
}

variable "cantidad_servidores" {
  description = "Cantidad de instancias EC2."
  type        = number
  default     = 2

  validation {
    condition     = var.cantidad_servidores >= 1 && var.cantidad_servidores <= 2
    error_message = "Para controlar costos, usa 1 o 2 instancias."
  }
}

variable "tipo_instancia" {
  description = "Tipo de instancia EC2 permitido por la cuota del laboratorio."
  type        = string
  default     = "t2.micro"
}

variable "mi_ip_cidr" {
  description = "IP pública del estudiante en formato CIDR, por ejemplo 203.0.113.10/32."
  type        = string
  default     = "0.0.0.0/0"
}

variable "crear_alb" {
  description = "Crear un Application Load Balancer. Si LabRole lo deniega, usar false."
  type        = bool
  default     = true
}

variable "crear_rds" {
  description = "Crear RDS MySQL. Desactivado por defecto para evitar costos y restricciones."
  type        = bool
  default     = false
}

variable "db_usuario" {
  description = "Usuario administrador de MySQL."
  type        = string
  default     = "adminlab"
}
