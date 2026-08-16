# CLD-004 :: RDS público, sem criptografia e com credenciais fracas em variável

resource "aws_db_instance" "this" {
  identifier     = var.db_identifier
  engine         = "postgres"
  engine_version = "13.4"
  instance_class = "db.t3.micro"
  allocated_storage = 20

  # (1) Instância publicamente acessível
  publicly_accessible = true

  # (2) Sem criptografia em repouso
  storage_encrypted = false

  # (3) Credenciais fracas/hardcoded (nunca faça isso em produção real)
  username = "admin"
  password = "Password123"

  # (4) Backups desabilitados
  backup_retention_period = 0

  # (5) Sem Multi-AZ (indisponibilidade em falha de zona)
  multi_az = false

  skip_final_snapshot = true

  tags = { Case = "CLD-004" }
}
