# 1. Consultar recursos existentes: VPC y subred por defecto.
# Esto evita crear una red nueva y reduce los permisos necesarios.
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# 2. Buscar automáticamente una AMI oficial de Amazon Linux 2023.
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 3. Grupo de seguridad para HTTP y SSH.
resource "aws_security_group" "web" {
  name_prefix = "${var.project_name}-"
  description = "Acceso web HTTP y administracion SSH para prueba Terraform"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH: restringir a la IP publica del estudiante"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    description = "Salida necesaria para actualizaciones y respuesta web"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-sg"
    Proyecto = var.project_name
  }
}

# 4. Módulo público del Terraform Registry para crear la instancia EC2.
# Se reutiliza el grupo de seguridad creado arriba.
module "web_server" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "5.8.0"

  name                        = "${var.project_name}-web"
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = sort(data.aws_subnets.default.ids)[0]
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y httpd
    systemctl enable httpd
    systemctl start httpd
    cat > /var/www/html/index.html <<'HTML'
    <!doctype html>
    <html lang="es">
      <head><meta charset="utf-8"><title>Prueba Terraform</title></head>
      <body>
        <h1>${var.web_page_text}</h1>
        <p>Servidor EC2 creado mediante infraestructura como código.</p>
      </body>
    </html>
    HTML
  EOF

  root_block_device = {
    encrypted = true
    type      = "gp3"
    size      = 8
  }

  tags = {
    Proyecto = var.project_name
    Gestion  = "Terraform"
  }
}
