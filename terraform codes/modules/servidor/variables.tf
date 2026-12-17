variable "nombre" { type = string }
variable "cantidad" { type = number }
variable "ami" { type = string }
variable "tipo_instancia" { type = string }
variable "subredes" { type = list(string) }
variable "security_group_id" { type = string }
variable "user_data" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}
