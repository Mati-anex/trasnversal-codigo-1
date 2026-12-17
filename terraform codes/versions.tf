terraform {
  required_version = ">= 1.5.0"

  # Backend local: no requiere crear un bucket S3 ni permisos IAM adicionales.
  backend "local" {
    path = "terraform.tfstate"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
