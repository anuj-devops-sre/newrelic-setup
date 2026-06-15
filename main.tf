provider "aws" {
  region = var.aws_region
}

resource "aws_instance" "newrelic" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.newrelic_sg.id]
  subnet_id                   = var.subnet_id
  associate_public_ip_address = true

  tags = {
    Name = "newrelic-server"
  }
}

resource "aws_security_group" "newrelic_sg" {
  name        = "newrelic-sg"
  description = "Allow SSH for New Relic agent server"
  vpc_id      = var.vpc_id

  ingress {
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

  tags = {
    Name = "newrelic-sg"
  }
}
