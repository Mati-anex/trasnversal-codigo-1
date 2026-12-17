data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_region" "current" {}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd*/ubuntu-noble-24.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
  lifecycle {
    postcondition {
      condition     = self.architecture == "x86_64"
      error_message = "La AMI obtenida debe ser x86_64."
    }
  }
}

data "http" "ip_publica" {
  url = "https://checkip.amazonaws.com/"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"
  name = "${local.nombre_base}-vpc"
  cidr = var.vpc_cidr
  azs  = local.azs

  public_subnets  = local.subredes_publicas
  private_subnets = local.subredes_datos
  create_igw = true
  enable_nat_gateway = local.es_prod && var.crear_subred_datos
  single_nat_gateway = true
  enable_dns_hostnames = true
  map_public_ip_on_launch = true
  tags = local.tags_comunes
}
