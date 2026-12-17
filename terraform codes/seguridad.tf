resource "aws_security_group" "alb" {
  count = var.crear_alb ? 1 : 0

  name        = "${local.prefijo}-alb-sg"
  description = "Permite HTTP desde Internet al balanceador"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "servidor" {
  name        = "${local.prefijo}-servidor-sg"
  description = "Acceso HTTP desde ALB o desde IP del estudiante"
  vpc_id      = module.vpc.vpc_id

  dynamic "ingress" {
    for_each = var.crear_alb ? [1] : []
    content {
      description     = "HTTP desde el ALB"
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      security_groups = [aws_security_group.alb[0].id]
    }
  }

  dynamic "ingress" {
    for_each = var.crear_alb ? [] : [var.mi_ip_cidr]
    content {
      description = "HTTP directo desde IP autorizada"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  ingress {
    description = "SSH desde IP autorizada (restringir antes de aplicar)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.mi_ip_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.tags_comunes
}
