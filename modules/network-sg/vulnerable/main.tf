# CLD-003 :: Security Group com ingress 0.0.0.0/0 em portas sensíveis

resource "aws_security_group" "app" {
  name        = var.sg_name
  description = "Vulnerable SG - CLD-003"
  vpc_id      = var.vpc_id

  # (1) SSH aberto para a internet
  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # (2) Banco de dados exposto publicamente
  ingress {
    description = "Postgres from anywhere"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # (3) Todas as portas liberadas para qualquer origem
  ingress {
    description = "All ports"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Case = "CLD-003" }
}
