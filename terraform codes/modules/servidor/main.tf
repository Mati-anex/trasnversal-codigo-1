resource "aws_instance" "servidor" {
  count                       = var.cantidad
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnets[count.index % length(var.subnets)]
  vpc_security_group_ids      = [var.security_group_id]
  associate_public_ip_address = var.associate_public_ip_address
  user_data                   = var.user_data
  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = merge(var.tags, { Name = "${var.nombre}-${count.index + 1}" })
}
