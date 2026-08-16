# CLD-005 :: Cluster EKS sem logging de auditoria/controle habilitado
# Dificulta detecção de atividades maliciosas (privilege escalation, exec em pods, etc.)

resource "aws_eks_cluster" "this" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = "1.27"

  vpc_config {
    subnet_ids              = var.subnet_ids
    endpoint_public_access  = true
    public_access_cidrs     = ["0.0.0.0/0"]
    endpoint_private_access = false
  }

  # (1) enabled_cluster_log_types ausente -> nenhum log de api/audit/authenticator
  # (2) endpoint público aberto para qualquer origem
  # (3) sem criptografia de secrets do cluster (encryption_config ausente)

  tags = { Case = "CLD-005" }
}
