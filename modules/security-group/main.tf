resource "aws_security_group" "alb" {
  name        = "${var.security_group_name}-alb-sg"
  description = "Allow web traffic to the public load balancer."
  vpc_id      = var.vpc_id
  egress      = []

  tags = merge(var.common_tags, {
    Name = "${var.security_group_name}-alb-sg"
  })
}

resource "aws_security_group" "app" {
  name        = "${var.security_group_name}-app-sg"
  description = "Allow application traffic only from the ALB."
  vpc_id      = var.vpc_id
  egress      = []

  tags = merge(var.common_tags, {
    Name = "${var.security_group_name}-app-sg"
  })
}

resource "aws_security_group" "db" {
  name        = "${var.security_group_name}-db-sg"
  description = "Allow MySQL only from application servers."
  vpc_id      = var.vpc_id
  egress      = []

  tags = merge(var.common_tags, {
    Name = "${var.security_group_name}-db-sg"
  })
}

locals {
  ingress_rules = {
    alb_http = {
      sg_id = aws_security_group.alb.id
      port  = 80
      from  = "0.0.0.0/0"
    }
  }

  egress_rules = {
    alb_to_app = {
      sg_id     = aws_security_group.alb.id
      port      = 8080
      dest_cidr = null
      dest_sg   = aws_security_group.app.id
    }

    app_https = {
      sg_id     = aws_security_group.app.id
      port      = 443
      dest_cidr = "0.0.0.0/0"
      dest_sg   = null
    }

    app_http = {
      sg_id     = aws_security_group.app.id
      port      = 80
      dest_cidr = "0.0.0.0/0"
      dest_sg   = null
    }

    app_to_db = {
      sg_id     = aws_security_group.app.id
      port      = 3306
      dest_cidr = null
      dest_sg   = aws_security_group.db.id
    }
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb" {
  for_each = local.ingress_rules

  security_group_id = each.value.sg_id
  cidr_ipv4         = each.value.from
  from_port         = each.value.port
  to_port           = each.value.port
  ip_protocol       = "tcp"
  description       = each.key
}

resource "aws_vpc_security_group_ingress_rule" "app" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
  description                  = "Application traffic from ALB"
}

resource "aws_vpc_security_group_ingress_rule" "db" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
  description                  = "MySQL from application tier"
}

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each = local.egress_rules

  security_group_id = each.value.sg_id
  ip_protocol       = "tcp"
  from_port         = each.value.port
  to_port           = each.value.port

  cidr_ipv4                    = each.value.dest_cidr
  referenced_security_group_id = each.value.dest_sg
  description                  = each.key
}
