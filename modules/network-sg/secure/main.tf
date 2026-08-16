# CLD-003 :: Security Group corrigido
# Contramedidas: sem 0.0.0.0/0 em portas de administração/DB,
# acesso via bastion/SSM, egress restrito, segmentação por camada.

resource "aws_security_group" "bastion" {
  name        = "${var.sg_name}-bastion"
  description = "Acesso SSH restrito a IPs corporativos"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH apenas de IPs corporativos"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.corporate_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Case = "CLD-003-fixed" }
}

resource "aws_security_group" "app" {
  name        = var.sg_name
  description = "Secure SG - CLD-003-fixed"
  vpc_id      = var.vpc_id

  # Apenas tráfego HTTPS do Load Balancer
  ingress {
    description     = "HTTPS from ALB only"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [var.alb_sg_id]
  }

  # Administração apenas via bastion (SSM preferencialmente, sem SSH direto)
  ingress {
    description     = "SSH apenas do bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    description = "Egress apenas para VPC interna e endpoints necessários"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = { Case = "CLD-003-fixed" }
}

resource "aws_security_group" "database" {
  name        = "${var.sg_name}-db"
  description = "Banco de dados acessível apenas pela SG de aplicação"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Postgres apenas do app"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = { Case = "CLD-003-fixed" }
}
