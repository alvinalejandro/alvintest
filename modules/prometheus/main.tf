terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.91.0"
    }
  }
}

resource "aws_security_group" "ec2_sg" {
  name        = "${var.project_name}-${var.environment}-prom-sg"
  description = "Security group for EC2 instances"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTP"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  #node exporter port
  egress {
    from_port   = 9100
    to_port     = 9100
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "prom_instance" {
  ami                         = var.ami_id
  associate_public_ip_address = var.public_ip
  instance_type               = var.prom_instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  key_name                    = var.key_name
  iam_instance_profile        = var.iam_instance_profile
  user_data = templatefile("${path.root}/scripts/install_prometheus.sh", {
    instance_name = "${var.project_name}-${var.environment}"
    region            = "${var.region}"
    sentinel_token = "${var.sentinel_token}"
  })

  tags = merge(
    var.default_tags,
    {
      Name = "${var.project_name}-${var.monitoring_instance_name}-${var.environment}"
    }
  )
}
