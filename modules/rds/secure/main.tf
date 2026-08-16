# CLD-004 :: RDS corrigido
# Contramedidas: não público, criptografado com KMS, credenciais via
# Secrets Manager, backups habilitados, Multi-AZ, deletion protection.

resource "aws_kms_key" "rds" {
  description             = "KMS key para RDS ${var.db_identifier}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "random_password" "master" {
  length  = 32
  special = true
}

resource "aws_secretsmanager_secret" "db_credentials" {
  name = "${var.db_identifier}-credentials"
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "app_admin"
    password = random_password.master.result
  })
}

resource "aws_db_instance" "this" {
  identifier        = var.db_identifier
  engine            = "postgres"
  engine_version    = "15.4"
  instance_class    = "db.t3.medium"
  allocated_storage = 50

  publicly_accessible = false
  storage_encrypted   = true
  kms_key_id          = aws_kms_key.rds.arn

  username = "app_admin"
  password = random_password.master.result

  backup_retention_period = 30
  multi_az                = true
  deletion_protection     = true

  vpc_security_group_ids = [var.db_sg_id]
  db_subnet_group_name   = var.db_subnet_group_name

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  skip_final_snapshot = false
  final_snapshot_identifier = "${var.db_identifier}-final"

  tags = { Case = "CLD-004-fixed" }
}
