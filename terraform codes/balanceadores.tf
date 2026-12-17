resource "aws_lb" "web" {
  count = var.crear_alb ? 1 : 0

  name               = local.nombre_alb
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb[0].id]
  subnets            = module.vpc.public_subnets

  enable_deletion_protection = false
  tags = local.tags_comunes
}

resource "aws_lb_target_group" "web" {
  count = var.crear_alb ? 1 : 0

  name     = substr("${local.prefijo}-tg", 0, 32)
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.vpc.vpc_id

  health_check {
    path                = "/"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = local.tags_comunes
}

resource "aws_lb_listener" "web" {
  count = var.crear_alb ? 1 : 0

  load_balancer_arn = aws_lb.web[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web[0].arn
  }
}

resource "aws_lb_target_group_attachment" "web" {
  for_each = var.crear_alb ? { for indice in range(local.cantidad_final) : tostring(indice) => indice } : {}

  target_group_arn = aws_lb_target_group.web[0].arn
  target_id        = module.servidor.ids[each.value]
  port             = 80
}
