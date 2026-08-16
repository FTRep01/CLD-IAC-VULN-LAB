# CLD-005 :: EKS corrigido
# Contramedidas: todos os logs de controle habilitados, endpoint público
# restrito, endpoint privado habilitado, secrets do cluster criptografados.

resource "aws_kms_key" "eks" {
  description             = "KMS key para secrets do cluster EKS ${var.cluster_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_eks_cluster" "this" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = "1.29"

  vpc_config {
    subnet_ids              = var.subnet_ids
    endpoint_public_access   = true
    public_access_cidrs      = var.corporate_cidrs
    endpoint_private_access  = true
  }

  enabled_cluster_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler",
  ]

  encryption_config {
    provider {
      key_arn = aws_kms_key.eks.arn
    }
    resources = ["secrets"]
  }

  tags = { Case = "CLD-005-fixed" }
}
