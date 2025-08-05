provider "aws" {
  region     = var.region
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
  token      = var.aws_session_token
}

# Crear clave SSH EC2
resource "aws_key_pair" "main_key" {
  key_name   = var.key_name
  public_key = file(var.public_key_path)
}

# Security Group
resource "aws_security_group" "alb_sg" {
  name        = "${var.instance_name}-sg"
  description = "Permitir trafico HTTP y SSH"
  vpc_id      = data.aws_subnet.selected.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Launch Template corregido (ingresar_template)
resource "aws_launch_template" "ingresar_template" {
  name_prefix   = "${var.instance_name}-lt-"
  image_id      = var.ami
  instance_type = var.instance_type
  key_name      = var.key_name

  user_data = filebase64(var.user_data_file)

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.alb_sg.id]
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = var.instance_name
    }
  }
}

# Auto Scaling Group corregido
resource "aws_autoscaling_group" "asg" {
  desired_capacity     = 2
  max_size             = 2
  min_size             = 2
  vpc_zone_identifier  = var.subnet_ids

  launch_template {
    id      = aws_launch_template.ingresar_template.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.tg.arn]

  tag {
    key                 = "Name"
    value               = var.instance_name
    propagate_at_launch = true
  }

  depends_on = [aws_launch_template.ingresar_template]
}

# Load Balancer
resource "aws_lb" "app_lb" {
  name               = "${var.instance_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = var.subnet_ids
}

# Target Group
resource "aws_lb_target_group" "tg" {
  name         = "${var.instance_name}-tg"
  port         = 80
  protocol     = "HTTP"
  vpc_id       = data.aws_subnet.selected.vpc_id
  target_type  = "instance"
}

# Listener
resource "aws_lb_listener" "alb_listener" {
  load_balancer_arn = aws_lb.app_lb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

# Obtener una subred para extraer el VPC
data "aws_subnet" "selected" {
  id = var.subnet_ids[0]
}

