resource "aws_security_group" "alb" {
  name        = "${local.nombre_base}-alb-sg"
  description = "HTTP publico para los balanceadores"
  vpc_id      = module.vpc.vpc_id

  dynamic "ingress" {
    for_each = local.puertos_http
    content {
      description = "HTTP publico"
      from_port = ingress.value
      to_port = ingress.value
      protocol = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
  egress {
    description = "Salida general"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags_comunes, { Name = "${local.nombre_base}-alb-sg" })
}

resource "aws_security_group" "instancias" {
  for_each    = local.alb_tipos
  name        = "${local.nombre_base}-${each.value}-sg"
  description = "HTTP de ALB, SSH solo en dev"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "HTTP desde los ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  dynamic "ingress" {
    for_each = local.reglas_admin
    content {
      description = ingress.value.nombre
      from_port = ingress.value.puerto
      to_port = ingress.value.puerto
      protocol = "tcp"
      cidr_blocks = ["${trimspace(data.http.ip_publica.response_body)}/32"]
    }
  }

  egress {
    description = "Salida general"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags_comunes, { Name = "${local.nombre_base}-${each.value}-sg" })
}

resource "aws_security_group" "mysql" {
  name        = "${local.nombre_base}-mysql-sg"
  description = "MySQL desde Docker y desde IP del estudiante, solo dev"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "MySQL desde backends"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.instancias["backend"].id]
  }
  dynamic "ingress" {
    for_each = var.environment == "dev" ? [3306] : []
    content {
      description = "MySQL de prueba desde equipo del estudiante"
      from_port = ingress.value
      to_port = ingress.value
      protocol = "tcp"
      cidr_blocks = ["${trimspace(data.http.ip_publica.response_body)}/32"]
    }
  }
  egress {
    description = "Salida general"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags_comunes, { Name = "${local.nombre_base}-mysql-sg" })
}
