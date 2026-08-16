# CLD-002 :: IAM com policy wildcard (Action:* Resource:*)
# Permite escalonamento de privilégios e movimentação lateral irrestrita.

resource "aws_iam_role" "app" {
  name = var.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ec2.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

# (1) Policy com privilégios administrativos totais anexada a uma role de app
resource "aws_iam_role_policy" "wildcard" {
  name = "wildcard-admin"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      }
    ]
  })
}

# (2) Access key de longa duração em vez de role temporária (anti-pattern)
resource "aws_iam_user" "service_account" {
  name = "${var.role_name}-svc"
}

resource "aws_iam_access_key" "service_account" {
  user = aws_iam_user.service_account.name
}

# (3) Sem MFA obrigatório, sem boundary, sem rotação de chaves
resource "aws_iam_user_policy" "service_account_admin" {
  name = "admin-inline"
  user = aws_iam_user.service_account.name
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "*", Resource = "*" }]
  })
}
