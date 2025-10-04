resource "aws_lb" "application_load_balancer" {
  count               = local.CreateNewAlb == "False" ? 1 : 0
  name                = join("-", [var.application_ci, substr(var.appname, 0, 20), var.environment, "alb"])
  internal            = true
  load_balancer_type  = "application"
  security_groups     = compact(flatten([aws_security_group.alb_security_group[0].id, var.additional_sg != "NA" ? [var.additional_sg] : [],contains(["dev","qa"], var.environment) && length(data.aws_security_group.sg_name) > 0 ? [data.aws_security_group.sg_name[0].id] : [], contains(["dev","qa"], var.environment) && length(data.aws_security_group.sg_name1) > 0 ? [data.aws_security_group.sg_name1[0].id] : []]))
  subnets             = data.aws_subnets.apptier_subnets.ids
  enable_deletion_protection = true
  drop_invalid_header_fields = true
  ip_address_type     = "ipv4"

  access_logs {
    bucket  = join("-", ["${data.aws_caller_identity.current.account_id}", "elbloggingbucketnew", "${data.aws_region.current.name}"])
    prefix  = "elb-logs"
    enabled = true
  }

  tags = {
    service_name = join("-", [var.service_dd_appci, var.appname])
  }
}

resource "aws_security_group" "alb_security_group" {
  count = local.CreateNewAlb == "False" ? 1 : 0
  name        = join("-", [var.application_ci, var.appname, var.environment, "lb-sg"])
  description = "Ingress and Egress configuration for the ALB"
  vpc_id      = data.aws_vpc.vpc.id

  dynamic "ingress" {
    for_each = local.alb_inbound_rules
    content {
      from_port        = ingress.value.from_port
      to_port          = ingress.value.to_port
      protocol         = ingress.value.protocol
      cidr_blocks      = lookup(ingress.value, "cidr_blocks", [])
      security_groups  = contains(keys(ingress.value), "source_sg_name") ? toset([data.aws_security_group.source_sg_id[ingress.value.source_sg_name].id]) : []
    }
  }

  dynamic "egress" {
    for_each = local.alb_outbound_rules
    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = egress.value.cidr_blocks
    }
  }
}

resource "aws_lb_listener" "listener_https" {
  count             = local.CreateNewAlb == "False" ? 1 : 0
  load_balancer_arn = aws_lb.application_load_balancer[0].arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = split(",", var.certificate_arn)[0]

  default_action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "Resource Not Found"
      status_code  = "404"
    }
  }
}

resource "aws_lb_listener_certificate" "additional_cert" {
  count           = local.CreateNewAlb == "False" ? length(split(",", var.certificate_arn)) - 1 : 0
  certificate_arn = split(",", var.certificate_arn)[count.index + 1]
  listener_arn    = aws_lb_listener.listener_https[0].arn
}

resource "aws_lb_target_group" "target_group" {
  name        = join("-", [var.application_ci, substr(var.appname, 0, 20), var.environment, "tg"])
  port        = var.app_container_port
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = data.aws_vpc.vpc.id
  deregistration_delay           = 60
  load_balancing_algorithm_type  = var.load_balancing_algorithm

  health_check {
    path                = var.health_check_path
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 10
    interval            = 50
  }
}

resource "aws_lb_listener_rule" "listener_rule" {
  listener_arn = local.CreateNewAlb == "False" ? aws_lb_listener.listener_https[0].arn : data.aws_lb_listener.shared_alb_listener_https[0].arn
  priority     = var.load_balancer_priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.target_group.arn
  }

  condition {
    path_pattern {
      values = [var.path_pattern]
    }
  }

  condition {
    host_header {
      values = [var.hosted_zone_name, var.gslburl]
    }
  }
}

resource "aws_security_group_rule" "update_container_sg_ingress_with_alb" {
  count                    = local.CreateNewAlb == "False" ? 1 : 0
  type                     = "ingress"
  from_port                = 8080
  to_port                  = 8080
  protocol                 = "tcp"
  security_group_id        = data.aws_security_group.container_security_group.id
  source_security_group_id = aws_security_group.alb_security_group[0].id
}