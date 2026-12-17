module "servidor_estatico" {
  source = "./modules/servidor"
  ami_id = data.aws_ami.ubuntu.id
  instance_type = local.instance_type
  cantidad = 1
  subnets = module.vpc.public_subnets
  security_group_id = aws_security_group.instancias["estatico"].id
  nombre = "${local.nombre_base}-estatico"
  user_data = templatefile("${path.module}/scripts/estatico.sh", {
    environment = upper(var.environment)
    integrantes = join(", ", local.integrantes_titulo)
  })
  associate_public_ip_address = true
  tags = local.tags_comunes
}

module "servidores_backend" {
  source = "./modules/servidor"
  ami_id = data.aws_ami.ubuntu.id
  instance_type = local.instance_type
  cantidad = local.backend_count
  subnets = local.es_prod ? module.vpc.private_subnets : module.vpc.public_subnets
  security_group_id = aws_security_group.instancias["backend"].id
  nombre = "${local.nombre_base}-backend"
  user_data = file("${path.module}/scripts/backend.sh")
  associate_public_ip_address = !local.es_prod
  tags = local.tags_comunes
}

resource "aws_lb_target_group_attachment" "estatico" {
  target_group_arn = aws_lb_target_group.web["estatico"].arn
  target_id = module.servidor_estatico.ids[0]
  port = 80
}

resource "aws_lb_target_group_attachment" "backend" {
  count = local.backend_count
  target_group_arn = aws_lb_target_group.web["backend"].arn
  target_id = module.servidores_backend.ids[count.index]
  port = 80
}
