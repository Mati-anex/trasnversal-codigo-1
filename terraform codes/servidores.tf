module "servidor" {
  source = "./modules/servidor"

  nombre            = "${local.prefijo}-web"
  cantidad          = local.cantidad_final
  ami               = data.aws_ami.ubuntu.id
  tipo_instancia    = var.tipo_instancia
  subredes          = module.vpc.public_subnets
  security_group_id = aws_security_group.servidor.id
  tags              = local.tags_comunes

  user_data = templatefile("${path.module}/templates/web.sh.tftpl", {
    proyecto    = title(replace(local.proyecto_slug, "-", " "))
    ambiente    = upper(local.ambiente)
    integrantes = local.integrantes_texto
  })
}
