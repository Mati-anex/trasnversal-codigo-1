variable "aws_region" {
  description = "Region AWS habilitada en el Learner Lab."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre corto para identificar los recursos."
  type        = string
  default     = "eft-terraform"
}

variable "instance_type" {
  description = "Tipo de instancia EC2. t2.micro suele ser una opción pequeña."
  type        = string
  default     = "t2.micro"
}

variable "allowed_ssh_cidr" {
  description = "Tu IP pública en formato CIDR, por ejemplo 203.0.113.10/32. Usa 0.0.0.0/0 solo para una prueba temporal."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrnetmask(var.allowed_ssh_cidr))
    error_message = "allowed_ssh_cidr debe ser un bloque CIDR válido."
  }
}

variable "web_page_text" {
  description = "Texto que mostrará la página de prueba."
  type        = string
  default     = "Terraform funciona en AWS Academy Learner Lab"
}
