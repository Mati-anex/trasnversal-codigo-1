variable "ami_id" {
  type        = string
  description = "AMI Ubuntu 24.04"
}
variable "instance_type" {
  type        = string
  description = "Tipo de EC2"
}
variable "cantidad" {
  type        = number
  description = "Numero de instancias"
  validation {
    condition     = var.cantidad >= 1
    error_message = "La cantidad debe ser mayor o igual a uno."
  }
}
variable "subnets" {
  type        = list(string)
  description = "Subredes donde distribuir instancias"
}
variable "security_group_id" {
  type        = string
  description = "ID del SG de las instancias"
}
variable "nombre" {
  type        = string
  description = "Prefijo de los nombres EC2"
}
variable "user_data" {
  type        = string
  description = "Script de preparacion de instancia"
}
variable "tags" {
  type        = map(string)
  description = "Etiquetas comunes"
}

variable "associate_public_ip_address" {
  type        = bool
  description = "Asignar direccion publica a las instancias"
}
