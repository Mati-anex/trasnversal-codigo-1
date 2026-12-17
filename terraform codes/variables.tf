variable "region" {
  type        = string
  description = "Region AWS del Learner Lab"
  default     = "us-east-1"
}

variable "environment" {
  type        = string
  description = "Ambiente: dev, qa o prod"
  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "environment debe ser dev, qa o prod."
  }
}

variable "empresa" {
  type        = string
  description = "Nombre corto de la empresa, letras minusculas, numeros y guiones"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,19}$", var.empresa))
    error_message = "empresa debe tener entre 2 y 20 caracteres, empezar con letra minuscula y contener solo letras minusculas, numeros o guiones."
  }
}

variable "proyecto" {
  type        = string
  description = "Nombre corto del proyecto, letras minusculas, numeros y guiones"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,19}$", var.proyecto))
    error_message = "proyecto debe tener entre 2 y 20 caracteres, empezar con letra minuscula y contener solo letras minusculas, numeros o guiones."
  }
}

variable "integrantes" {
  type        = list(string)
  description = "Nombres de los integrantes del equipo"
  validation {
    condition     = length(var.integrantes) >= 1 && alltrue([for integrante in var.integrantes : length(trimspace(integrante)) > 0])
    error_message = "integrantes debe contener al menos un nombre no vacio."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR IPv4 de la VPC, se deriva el subnetting a partir de este"
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 1)) && can(cidrnetmask(var.vpc_cidr)) && can(cidrsubnet(var.vpc_cidr, 8, 5))
    error_message = "vpc_cidr debe ser IPv4 con espacio suficiente para subredes usando 8 bits adicionales."
  }
}

variable "cantidad_zonas" {
  type        = number
  description = "Cantidad de zonas disponibles que se utilizaran, 2 o 3"
  validation {
    condition     = contains([2, 3], var.cantidad_zonas)
    error_message = "cantidad_zonas debe ser 2 o 3."
  }
}

variable "crear_subred_datos" {
  type        = bool
  description = "Crear subredes privadas para datos y, en produccion, servidores backend"
}

variable "conservar_datos" {
  type        = bool
  description = "Solicitar snapshot final al destruir RDS en dev"
}

variable "snapshot_restauracion" {
  type        = string
  description = "Identificador de snapshot RDS a restaurar o null cuando no hay snapshot"
  default     = null
  nullable    = true
  validation {
    condition     = var.snapshot_restauracion == null ? true : length(trimspace(var.snapshot_restauracion)) > 0
    error_message = "snapshot_restauracion debe ser null o un identificador no vacio."
  }
}


variable "db_username" {
  type        = string
  description = "Usuario administrador de MySQL para una base nueva."
  default     = "adminuser"
  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,15}$", var.db_username))
    error_message = "db_username debe comenzar con una letra y contener hasta 16 caracteres alfanumericos o guion bajo."
  }
}
