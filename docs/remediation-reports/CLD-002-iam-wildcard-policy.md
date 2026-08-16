# CLD-002 — Policy IAM com privilégios totais (`*`/`*`)

**Severidade:** Crítica
**Módulo:** `modules/iam`
**CWE relacionado:** CWE-269 (Improper Privilege Management)
**Mapeamento:** CIS AWS Foundations 1.16 · MITRE ATT&CK T1078.004 (Valid Accounts: Cloud Accounts)

## Descrição
A role de aplicação recebe uma policy inline com `"Action": "*"` e
`"Resource": "*"`, equivalente a permissões de administrador da conta.
Adicionalmente, um usuário de serviço é criado com access key estática e a
mesma policy administrativa.

## Impacto
- Qualquer workload que assuma essa role pode escalar privilégios,
  modificar IAM, criar backdoors ou apagar recursos de toda a conta.
- Access keys estáticas de longa duração aumentam a superfície de exposição
  (podem vazar em logs, repositórios, imagens de container etc.).

## Correção aplicada
1. Policy reescrita como *least privilege*: apenas `s3:GetObject`,
   `s3:PutObject`, `s3:ListBucket` no bucket da aplicação e permissões
   mínimas de CloudWatch Logs.
2. `permissions_boundary` aplicado à role, negando explicitamente
   `iam:*`, `organizations:*` e `account:*` mesmo que uma policy futura
   seja adicionada incorretamente.
3. Remoção completa do usuário IAM com access key estática — autenticação
   passa a ser via role assumida (ou OIDC/IRSA em contexto Kubernetes).
4. Condição `aws:RequestedRegion` na trust policy para reduzir blast radius.

## Validação
- `checkov` (`CKV_AWS_40` — no full admin privileges): PASS.
- OPA (`tests/policies/iam_wildcard.rego`): PASS.
- Revisão manual via IAM Access Analyzer recomendada em produção.

## Referências
- CIS AWS Foundations Benchmark, seção 1.16.
- AWS IAM Best Practices — "Grant least privilege".
