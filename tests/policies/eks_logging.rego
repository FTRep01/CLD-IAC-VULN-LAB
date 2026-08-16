package terraform.cld005

# CLD-005: falha se o cluster EKS não habilitar todos os tipos de log
# de controle exigidos, ou se o endpoint público não for restrito.

required_logs := {"api", "audit", "authenticator", "controllerManager", "scheduler"}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_eks_cluster"
  enabled := {log | log := resource.change.after.enabled_cluster_log_types[_]}
  missing := required_logs - enabled
  count(missing) > 0
  msg := sprintf("CLD-005: %s não habilita os logs: %v", [resource.address, missing])
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_eks_cluster"
  vpc_config := resource.change.after.vpc_config[_]
  vpc_config.public_access_cidrs[_] == "0.0.0.0/0"
  msg := sprintf("CLD-005: %s expõe o endpoint da API para 0.0.0.0/0", [resource.address])
}
