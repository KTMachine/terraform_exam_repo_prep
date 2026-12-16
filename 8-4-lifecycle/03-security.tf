# this holds create_before_destroy:

# create_before_destroy: the new group is created before the old one is removed

# name_prefix lets both exist at once; a fixed name would clash.
resource "aws_security_group" "web" {
  name_prefix = "lifecycle-web-"
  description = var.sg_description
  vpc_id      = aws_vpc.lab.id

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "lifecycle-web"
  }

  lifecycle {
    create_before_destroy = true
  }
}