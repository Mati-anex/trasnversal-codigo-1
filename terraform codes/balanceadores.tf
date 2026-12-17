resource "aws_lb" "web" {
  for_each           = local.alb_tipos
  name               = trimsuffix(trimsuffix(substr(format("%s-%s-alb", local.nombre_base, each.value), 0, 32), "-"), "-")
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = module.vpc.public_subnets
  tags               = merge(local.tags_comunes, { Name = trimsuffix(trimsuffix(substr(format("%s-%s-alb", local.nombre_base, each.value), 0, 32), "-"), "-") })
}

resource "aws_lb_target_group" "web" {
  for_each    = local.alb_tipos
  name        = trimsuffix(trimsuffix(substr(format("%s-%s-tg", local.nombre_base, each.value), 0, 32), "-"), "-")
  port        = 80
  protocol    = "HTTP"
  vpc_id      = module.vpc.vpc_id
  target_type = "instance"
  health_check {
    enabled = true
    path = "/"
    protocol = "HTTP"
    matcher = "200"
    healthy_threshold = 2
    unhealthy_threshold = 2
    interval = 30
    timeout = 5
  }
  tags = merge(local.tags_comunes, { Name = trimsuffix(trimsuffix(substr(format("%s-%s-tg", local.nombre_base, each.value), 0, 32), "-"), "-") })
}

resource "aws_lb_listener" "web" {
  for_each          = local.alb_tipos
  load_balancer_arn = aws_lb.web[each.key].arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web[each.key].arn
  }
  tags = merge(local.tags_comunes, { Name = "${local.nombre_base}-${each.value}-listener" })
}
