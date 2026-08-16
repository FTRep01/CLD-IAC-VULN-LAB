# CLD-001 :: Vulnerable S3 bucket
# Intencionalmente inseguro para fins didáticos. NÃO usar em produção.

resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name

  tags = {
    Project = "CLD-IAC-VULN-LAB"
    Case    = "CLD-001"
  }
}

# (1) Bucket ACL pública
resource "aws_s3_bucket_acl" "this" {
  bucket = aws_s3_bucket.this.id
  acl    = "public-read-write"
}

# (2) Sem bloqueio de acesso público
resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# (3) Sem criptografia server-side
# (bloco aws_s3_bucket_server_side_encryption_configuration ausente de propósito)

# (4) Sem versionamento (facilita ransomware/exclusão maliciosa)
resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Disabled"
  }
}

# (5) Sem logging de acesso
# (bloco aws_s3_bucket_logging ausente de propósito)

# (6) Policy que permite leitura/escrita para qualquer principal
resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadWrite"
        Effect    = "Allow"
        Principal = "*"
        Action    = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource  = ["${aws_s3_bucket.this.arn}/*"]
      }
    ]
  })
}
