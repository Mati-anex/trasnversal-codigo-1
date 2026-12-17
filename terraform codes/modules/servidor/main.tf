resource "aws_instance" "this" {
  count = var.cantidad

  ami                         = var.ami
  instance_type               = var.tipo_instancia
  subnet_id                   = element(var.subredes, count.index)
  vpc_security_group_ids      = [var.security_group_id]
  associate_public_ip_address = true
  user_data                   = var.user_data
  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  tags = merge(var.tags, {
    Name = format("%s-%02d", var.nombre, count.index + 1)
  })
}
