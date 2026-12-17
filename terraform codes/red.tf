module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = local.prefijo
  cidr = var.vpc_cidr
  azs  = local.zonas

  public_subnets = local.subredes_publicas

  # Diseño económico para Learner Lab: sin NAT Gateway ni subredes privadas.
  enable_nat_gateway     = false
  single_nat_gateway     = false
  enable_vpn_gateway     = false
  map_public_ip_on_launch = true

  tags = local.tags_comunes
}
