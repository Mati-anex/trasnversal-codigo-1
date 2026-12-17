provider "aws" {
  region = var.region

  # No se crean roles IAM. Terraform utiliza las credenciales temporales
  # entregadas por AWS Academy Learner Lab (LabRole).
  default_tags {
    tags = local.tags_comunes
  }
}
