package terraform.cld003

# CLD-003: falha se alguma regra de ingress permitir 0.0.0.0/0 em portas
# administrativas (22, 3389) ou de banco de dados (3306, 5432, 1433, 6379).

sensitive_ports := {22, 3389, 3306, 5432, 1433, 6379}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_security_group"
  ingress := resource.change.after.ingress[_]
  ingress.cidr_blocks[_] == "0.0.0.0/0"
  sensitive_ports[ingress.from_port]
  msg := sprintf("CLD-003: %s expõe a porta %d para 0.0.0.0/0", [resource.address, ingress.from_port])
}
