# Demonstração: detectando uma cadeia de ataque (CLD-CHAIN-01)

> Objetivo didático: mostrar como misconfigurations aparentemente isoladas se
> combinam em uma cadeia de comprometimento completa — e como cada estágio é
> detectado pelas políticas deste repositório **antes** do deploy.

## Cenário

Um atacante externo teria como alvo o `environments/vulnerable-stack`.

```
[1] Reconhecimento          [2] Acesso inicial           [3] Escalonamento
 Bucket S3 público    --->   Credenciais/config      --->  Role IAM com
 (CLD-001)                   expostas no bucket            policy wildcard
                                                             (CLD-002)
        |                                                        |
        v                                                        v
[4] Movimento lateral                                  [5] Persistência /
 SG permite RDP/SSH/DB                                  exfiltração
 de 0.0.0.0/0 (CLD-003)  ------------------------->      RDS público e sem
                                                          criptografia (CLD-004)
        |
        v
[6] Evasão de detecção
 Cluster EKS sem logging de auditoria habilitado (CLD-005)
 -> atacante executa comandos em pods sem deixar rastro no CloudTrail/EKS audit log
```

## Passo a passo

1. **Reconhecimento (CLD-001).** O bucket `cld-lab-vuln-data` está com ACL
   `public-read-write` e sem `public_access_block`. Um scanner simples
   (`aws s3 ls s3://cld-lab-vuln-data --no-sign-request`) já revela arquivos,
   incluindo (hipoteticamente) um `.env` ou `kubeconfig` deixado por engano.

2. **Acesso inicial (CLD-002).** Com credenciais encontradas no bucket, o
   atacante assume a role `cld-lab-vuln-role`, que possui uma policy inline
   `Action:* / Resource:*` — ou seja, acesso administrativo completo à conta.

3. **Movimento lateral (CLD-003).** O Security Group `cld-lab-vuln-sg` libera
   SSH (22), Postgres (5432) e todas as portas TCP para `0.0.0.0/0`. O
   atacante identifica e ataca diretamente a instância de banco de dados.

4. **Exfiltração (CLD-004).** O RDS está `publicly_accessible = true` e
   `storage_encrypted = false`, com credenciais fracas. O atacante conecta
   diretamente e extrai o dump do banco.

5. **Evasão (CLD-005).** Como o cluster EKS não tem `enabled_cluster_log_types`
   configurado, comandos executados em pods (`kubectl exec`) não geram audit
   logs — dificultando a resposta a incidentes.

## Como este repositório detecta cada estágio

| Estágio | Ferramenta usada no CI | Resultado esperado |
|---|---|---|
| 1 – Bucket público | `checkov` (`CKV_AWS_20`), `tfsec` (`aws-s3-block-public-acls`) | FAIL no plano |
| 2 – IAM wildcard | `checkov` (`CKV_AWS_40`), OPA `iam_wildcard.rego` | FAIL no plano |
| 3 – SG aberto | `tfsec` (`aws-vpc-no-public-ingress-sgr`), OPA `sg_open_ingress.rego` | FAIL no plano |
| 4 – RDS público/sem criptografia | `checkov` (`CKV_AWS_16`,`CKV_AWS_17`), OPA `rds_public_unencrypted.rego` | FAIL no plano |
| 5 – EKS sem logging | `checkov` (`CKV_AWS_58`), OPA `eks_logging.rego` | FAIL no plano |

Executando os mesmos scanners contra `environments/secure-stack`, todos os
estágios são bloqueados **antes** de qualquer recurso ser provisionado — a
cadeia de ataque completa deixa de existir porque cada elo foi corrigido
individualmente (ver `docs/remediation-reports/`).

## Reproduzindo localmente

```bash
# 1. Gere o plano do stack vulnerável
cd environments/vulnerable-stack && terraform init && terraform plan -out=p.tfplan
terraform show -json p.tfplan > plan.json

# 2. Rode os scanners
../../scans/run-checkov.sh
../../scans/run-tfsec.sh
conftest test -p ../../tests/policies plan.json

# 3. Compare com o stack seguro
cd ../secure-stack && terraform init && terraform plan -out=p.tfplan
terraform show -json p.tfplan > plan.json
conftest test -p ../../tests/policies plan.json
```
