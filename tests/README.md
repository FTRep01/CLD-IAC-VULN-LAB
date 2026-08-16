# Testes de política (OPA / Conftest)

Cada arquivo `.rego` corresponde a um caso `CLD-0XX` e é validado contra o
plano do Terraform em formato JSON.

## Uso

```bash
cd environments/vulnerable-stack
terraform init
terraform plan -out=plan.tfplan
terraform show -json plan.tfplan > plan.json

conftest test -p ../../tests/policies plan.json
# Esperado: todas as políticas FALHAM (o stack é intencionalmente vulnerável)

cd ../secure-stack
terraform init
terraform plan -out=plan.tfplan
terraform show -json plan.tfplan > plan.json

conftest test -p ../../tests/policies plan.json
# Esperado: todas as políticas PASSAM
```

## Cobertura

| Política                      | Caso     | O que valida |
|--------------------------------|----------|---------------|
| `s3_public_access.rego`        | CLD-001  | Bloqueio de acesso público / ACL |
| `iam_wildcard.rego`            | CLD-002  | Policies com `Action:*`/`Resource:*` |
| `sg_open_ingress.rego`         | CLD-003  | Ingress 0.0.0.0/0 em portas sensíveis |
| `rds_public_unencrypted.rego`  | CLD-004  | RDS público ou sem criptografia |
| `eks_logging.rego`             | CLD-005  | Logging de controle e endpoint público do EKS |
