resource "aws_security_group" "alb" {
  name        = "daas-alb-sg"
  description = "Security group for Application Load Balancer - allows HTTP and HTTPS inbound"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTP inbound for redirect"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS inbound"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow outbound to app tier only"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = var.private_subnets
  }

  tags = {
    Name = "daas-alb-sg"
  }
}

resource "aws_security_group" "app" {
  name        = "daas-app-sg"
  description = "Security group for application tier - allows inbound from ALB only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Allow inbound from ALB only"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow outbound to data tier only"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.data_subnets
  }

  tags = {
    Name = "daas-app-sg"
  }
}

resource "aws_security_group" "data" {
  name        = "daas-data-sg"
  description = "Security group for data tier - allows inbound from app tier only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Allow PostgreSQL from app tier only"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = {
    Name = "daas-data-sg"
  }
}
