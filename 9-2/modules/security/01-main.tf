# ALB: open to the internet on 80 (and 443 when a domain is set).
resource "aws_security_group" "alb" {
  name_prefix = "${var.name}-alb-"
  description = "Public HTTP/HTTPS to the load balancer"
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.name}-alb-sg" }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "HTTP from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  count = var.enable_https ? 1 : 0

  security_group_id = aws_security_group.alb.id
  description       = "HTTPS from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Forward to app servers"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

# App servers: port 80 only from the ALB's security group, never from the internet.
resource "aws_security_group" "app" {
  name_prefix = "${var.name}-app-"
  description = "App servers, reachable only from the ALB"
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.name}-app-sg" }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "HTTP from the ALB only"
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

# Outbound HTTPS so dnf can reach the S3 repos (and the internet if NAT is on).
resource "aws_vpc_security_group_egress_rule" "app_https_out" {
  security_group_id = aws_security_group.app.id
  description       = "HTTPS out for package installs"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# ---------- EC2 Instance Connect Endpoint (free) ----------
# Lets `aws ec2-instance-connect ssh --connection-type eice` reach private instances.
resource "aws_security_group" "eice" {
  count = var.enable_instance_connect ? 1 : 0

  name_prefix = "${var.name}-eice-"
  description = "EC2 Instance Connect Endpoint"
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.name}-eice-sg" }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_egress_rule" "eice_ssh" {
  count = var.enable_instance_connect ? 1 : 0

  security_group_id            = aws_security_group.eice[0].id
  description                  = "SSH to app servers"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "app_ssh_from_eice" {
  count = var.enable_instance_connect ? 1 : 0

  security_group_id            = aws_security_group.app.id
  description                  = "SSH from the Instance Connect Endpoint only"
  referenced_security_group_id = aws_security_group.eice[0].id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

resource "aws_ec2_instance_connect_endpoint" "this" {
  count = var.enable_instance_connect ? 1 : 0

  subnet_id          = var.eice_subnet_id
  security_group_ids = [aws_security_group.eice[0].id]
  preserve_client_ip = false
  tags               = { Name = "${var.name}-eice" }
}
