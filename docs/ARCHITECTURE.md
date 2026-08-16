# Arquitetura — CLD-IAC-VULN-LAB

## Visão geral

O repositório é organizado em **módulos pareados** (`vulnerable/` e
`secure/`) que representam o mesmo recurso de infraestrutura em dois
estados: intencionalmente inseguro e corrigido (hardened). Dois
**ambientes** (`environments/`) compõem esses módulos em stacks completas,
prontas para `terraform plan`.

```
                         ┌────────────────────────────┐
                         │        environments/        │
                         │  vulnerable-stack  secure-stack │
                         └───────────┬──────────┬──────┘
                                     │          │
                 ┌───────────────────┴───┐  ┌───┴────────────────────┐
                 │        modules/        │  │        modules/         │
                 │  s3-bucket/vulnerable  │  │  s3-bucket/secure       │
                 │  iam/vulnerable        │  │  iam/secure             │
                 │  network-sg/vulnerable │  │  network-sg/secure      │
                 │  rds/vulnerable        │  │  rds/secure             │
                 │  eks-logging/vulnerable│  │  eks-logging/secure     │
                 └────────────────────────┘  └─────────────────────────┘
                                     │          │
                                     ▼          ▼
                         ┌────────────────────────────┐
                         │     scans/ (checkov, tfsec)  │
                         │     tests/policies (OPA)     │
                         └───────────┬──────────────────┘
                                     ▼
                     docs/remediation-reports/CLD-0XX-*.md
```

## Componentes por caso

| Caso | Serviço AWS | Vulnerabilidade central |
|------|-------------|--------------------------|
| CLD-001 | S3 | Bucket público, sem criptografia/versionamento/logging |
| CLD-002 | IAM | Policy `Action:*`/`Resource:*`, access key estática |
| CLD-003 | EC2 Security Group | Ingress 0.0.0.0/0 em portas administrativas/DB |
| CLD-004 | RDS | Instância pública, sem criptografia, credenciais fracas |
| CLD-005 | EKS | Logging de controle desabilitado, endpoint público irrestrito |

## Fluxo de uso recomendado

1. `terraform plan` no stack vulnerável → gerar `plan.json`.
2. Rodar `checkov`, `tfsec` e `conftest` (OPA) contra o plano.
3. Comparar os achados com o stack seguro (mesmos scanners, zero findings).
4. Ler o relatório de remediação correspondente em
   `docs/remediation-reports/`.
5. (Opcional) Aplicar o stack vulnerável **apenas** em conta AWS sandbox
   isolada e descartável, nunca em conta com dados reais.
