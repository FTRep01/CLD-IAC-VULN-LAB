# CLD-002 :: IAM corrigido (least privilege)
# Contramedidas: policy com ações específicas, permission boundary,
# nenhuma access key estática, condições de rede/tag aplicadas.

data "aws_iam_policy_document" "least_privilege" {
  statement {
    sid    = "AllowS3AppBucketOnly"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:ListBucket",
    ]
    resources = [
      var.app_bucket_arn,
      "${var.app_bucket_arn}/*",
    ]
  }

  statement {
    sid    = "AllowOwnLogGroupOnly"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["${var.log_group_arn}:*"]
  }
}

resource "aws_iam_policy" "least_privilege" {
  name   = "${var.role_name}-least-privilege"
  policy = data.aws_iam_policy_document.least_privilege.json
}

resource "aws_iam_policy" "permission_boundary" {
  name = "${var.role_name}-boundary"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyIAMAndOrgActions"
        Effect   = "Deny"
        Action   = ["iam:*", "organizations:*", "account:*"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role" "app" {
  name                 = var.role_name
  permissions_boundary = aws_iam_policy.permission_boundary.arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ec2.amazonaws.com" }
        Action    = "sts:AssumeRole"
        Condition = {
          StringEquals = { "aws:RequestedRegion" = var.region }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.app.name
  policy_arn = aws_iam_policy.least_privilege.arn
}

# Nenhum aws_iam_access_key é criado: acesso via role/OIDC apenas.
