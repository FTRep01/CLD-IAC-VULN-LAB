# CLD-004 — RDS público, sem criptografia e com credenciais fracas

**Severidade:** Crítica
**Módulo:** `modules/rds`
**CWE relacionado:** CWE-311 (Missing Encryption of Sensitive Data), CWE-521 (Weak Password Requirements)
**Mapeamento:** CIS AWS Foundations 2.3 · OWASP Cloud-Native Top 10 CCC-04

## Descrição
A instância RDS é criada com `publicly_accessible = true`,
`storage_encrypted = false`, backups desabilitados, sem Multi-AZ e com
credenciais estáticas fracas (`admin` / `Password123`) definidas em código.

## Impacto
- Exposição direta do banco de dados à internet.
- Dados sensíveis armazenados sem criptografia em repouso.
- Credenciais previsíveis facilitam ataque de força bruta ou uso direto
  caso o Terraform state vaze.
- Sem backup, qualquer incidente (exclusão acidental ou maliciosa) é
  irreversível.

## Correção aplicada
1. `publicly_accessible = false`; acesso apenas via SG de aplicação
   dentro da VPC.
2. `storage_encrypted = true` com chave KMS dedicada e rotação habilitada.
3. Credenciais geradas dinamicamente (`random_password`) e armazenadas no
   AWS Secrets Manager — nunca hardcoded no código.
4. `backup_retention_period = 30`, `multi_az = true`,
   `deletion_protection = true`.
5. `enabled_cloudwatch_logs_exports` habilitado para auditoria.

## Validação
- `checkov` (`CKV_AWS_16`, `CKV_AWS_17`): PASS.
- OPA (`tests/policies/rds_public_unencrypted.rego`): PASS.

## Referências
- CIS AWS Foundations Benchmark, seção 2.3.
- AWS Well-Architected — "Protecting Data at Rest and in Transit".
