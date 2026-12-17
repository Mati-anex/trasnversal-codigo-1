# RDS es opcional. Se mantiene para demostrar otro tipo de recurso,
# pero queda desactivado por defecto para reducir costos en Learner Lab.
resource "random_password" "db" {
  count            = var.crear_rds ? 1 : 0
  length           = 16
  special          = true
  override_special = "!#$%*-_"
}

resource "aws_db_subnet_group" "datos" {
  count      = var.crear_rds ? 1 : 0
  name       = "${local.prefijo}-db-subnets"
  subnet_ids = module.vpc.public_subnets
  tags       = local.tags_comunes
}

resource "aws_security_group" "db" {
  count       = var.crear_rds ? 1 : 0
  name        = "${local.prefijo}-db-sg"
  description = "MySQL accesible desde los servidores"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "MySQL desde el grupo de servidores"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.servidor.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "mysql" {
  count = var.crear_rds ? 1 : 0

  identifier             = "${local.prefijo}-mysql"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp2"
  db_name                = "app"
  username               = var.db_usuario
  password               = random_password.db[0].result
  db_subnet_group_name   = aws_db_subnet_group.datos[0].name
  vpc_security_group_ids = [aws_security_group.db[0].id]
  publicly_accessible    = false
  skip_final_snapshot    = true
  backup_retention_period = local.cfg.backup

  tags = local.tags_comunes
}
