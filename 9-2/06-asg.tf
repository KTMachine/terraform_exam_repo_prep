# Latest Amazon Linux 2023 AMI, looked up through the public SSM parameter.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_launch_template" "app" {
  name_prefix   = "${var.lab}-"
  image_id      = data.aws_ssm_parameter.al2023.value
  instance_type = var.instance_type

  vpc_security_group_ids = [aws_security_group.app.id]

  # Your script. templatefile() fills in ${lab} and ${app_version}.
  user_data = base64encode(templatefile("${path.module}/user-data.sh.tftpl", {
    lab         = var.lab
    app_version = var.app_version
  }))

  metadata_options {
    http_tokens                 = "required" # IMDSv2 only
    http_put_response_hop_limit = 1
  }

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size           = 8
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "${var.lab}-app" }
  }

  tag_specifications {
    resource_type = "volume"
    tags          = { Name = "${var.lab}-app" }
  }
}

resource "aws_autoscaling_group" "app" {
  name_prefix         = "${var.lab}-"
  min_size            = var.asg_min
  max_size            = var.asg_max
  desired_capacity    = var.asg_desired
  vpc_zone_identifier = [for s in aws_subnet.private : s.id]
  target_group_arns   = [aws_lb_target_group.app.arn]

  health_check_type         = "ELB" # replace instances the ALB marks unhealthy, not just dead ones
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.app.id
    version = aws_launch_template.app.latest_version
  }

  # A new launch template version (e.g. changed user data) rolls instances.
  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
  }

  tag {
    key                 = "Name"
    value               = "${var.lab}-app"
    propagate_at_launch = true
  }

  lifecycle {
    # The scaling policy changes desired capacity; don't fight it on every plan.
    ignore_changes = [desired_capacity]
  }

  depends_on = [aws_vpc_endpoint.s3] # user data needs S3 to install packages
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "${var.lab}-cpu-target"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = var.cpu_target
  }
}
