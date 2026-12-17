resource "random_id" "snapshot" {
  byte_length = 4
}

resource "random_password" "mysql" {
  length = 20
  special = false
}

# Activa o desactiva el recurso completo con count condicional.
resource "aws_db_subnet_group" "datos" {
  count      = var.crear_subred_datos ? 1 : 0
  name       = "${local.nombre_base}-db-private"
  subnet_ids = module.vpc.private_subnets
  tags       = merge(local.tags_comunes, { Name = "${local.nombre_base}-db-private" })
}

resource "aws_db_subnet_group" "publicas" {
  count      = var.crear_subred_datos ? 0 : 1
  name       = "${local.nombre_base}-db-public"
  subnet_ids = module.vpc.public_subnets
  tags       = merge(local.tags_comunes, { Name = "${local.nombre_base}-db-public" })
}

resource "aws_db_instance" "mysql" {
  identifier             = "${local.nombre_base}-mysql"
  engine                 = "mysql"
  engine_version         = var.snapshot_restauracion == null ? "8.0" : null
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp2"
  db_name                = var.snapshot_restauracion == null ? "appdb" : null
  username               = var.snapshot_restauracion == null ? var.db_username : null
  password               = var.snapshot_restauracion == null ? random_password.mysql.result : null
  snapshot_identifier    = var.snapshot_restauracion
  db_subnet_group_name   = var.crear_subred_datos ? aws_db_subnet_group.datos[0].name : aws_db_subnet_group.publicas[0].name
  vpc_security_group_ids = [aws_security_group.mysql.id]
  publicly_accessible    = var.environment == "dev" && !var.crear_subred_datos
  multi_az               = local.es_prod ? true : false
  skip_final_snapshot    = !(local.es_prod || var.environment == "qa" || var.conservar_datos)
  final_snapshot_identifier = "${local.nombre_base}-final-${random_id.snapshot.hex}"
  deletion_protection    = local.es_prod ? true : false
  backup_retention_period = local.backup_days
  apply_immediately      = true
  tags                   = merge(local.tags_comunes, { Name = "${local.nombre_base}-mysql" })

  lifecycle {
    precondition {
      condition     = !local.es_prod || (var.crear_subred_datos && local.instance_type != "t3.micro" && local.zonas_usadas == 3)
      error_message = "prod requiere crear_subred_datos=true, 3 zonas y servidores no micro."
    }
  }
}
