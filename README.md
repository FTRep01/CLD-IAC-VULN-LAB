# CLD-IAC-VULN-LAB

**Laboratório de infraestrutura vulnerável (Terraform / IaC) com correção documentada, inspirado em projetos como Terragoat, mas construído do zero com foco em rastreabilidade caso-a-caso.**

![status](https://img.shields.io/badge/status-active-2ea44f)
![focus](https://img.shields.io/badge/focus-iac%20security-cf222e)
![scope](https://img.shields.io/badge/scope-defensive%20research-0969da)
![iac](https://img.shields.io/badge/iac-terraform-844fba)
![reports](https://img.shields.io/badge/reports-Markdown-6e7781)
![validation](https://img.shields.io/badge/validation-checkov%20%7C%20tfsec%20%7C%20OPA-2ea44f)

> ⚠️ **Aviso importante:** todo o código em `modules/*/vulnerable` e
> `environments/vulnerable-stack` é **intencionalmente inseguro** para fins
> educacionais. Nunca aplique (`terraform apply`) esses módulos em uma conta
> AWS com dados reais ou em produção. Use apenas em contas sandbox
> descartáveis, isoladas por Organization SCP, sem dados sensíveis.

---

## O que é

Este repositório contém **cinco casos de misconfiguration** em infraestrutura
AWS provisionada via Terraform (S3, IAM, Security Groups, RDS e EKS), cada um
com:

- Uma versão **vulnerável** (`modules/*/vulnerable`) — o "antes".
- Uma versão **corrigida** (`modules/*/secure`) — o "depois".
- Um **relatório de remediação** em `docs/remediation-reports/`, no formato
  usado por times de AppSec/Cloud Security: descrição, evidência, impacto,
  correção aplicada, validação e referências.
- Cobertura por **scanners de IaC** (Checkov, tfsec) e por **políticas OPA/
  Conftest** que falham no plano vulnerável e passam no plano corrigido.

## Por que este projeto existe

Times de segurança em nuvem frequentemente precisam **demonstrar** o
antes/depois de uma correção — para auditoria, para treinamento interno, ou
para portfólio profissional. A maioria dos labs públicos (Terragoat,
CloudGoat) foca só no "quebrado". Este projeto vai um passo além:

1. Cada vulnerabilidade tem uma **contrapartida corrigida no mesmo padrão de
   módulo**, facilitando o diff lado a lado.
2. Cada caso tem um **relatório de remediação rastreável** (`CLD-0XX`),
   mapeado para CIS Benchmarks, CWE e MITRE ATT&CK.
3. Existe uma **cadeia de ataque completa** (`attack-chain-demo/DEMO.md`)
   amarrando os cinco casos isolados em um cenário realista de
   comprometimento ponta a ponta — e mostrando como o pipeline de scanning
   interrompe essa cadeia antes do deploy.

## Arquitetura

```
environments/{vulnerable-stack,secure-stack}
        │
        ▼
modules/{s3-bucket,iam,network-sg,rds,eks-logging}/{vulnerable,secure}
        │
        ▼
scans/ (checkov, tfsec)  +  tests/policies (OPA/Conftest)
        │
        ▼
docs/remediation-reports/CLD-0XX-*.md
```

Veja o detalhamento completo em [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)
e a modelagem de ameaças em [`docs/THREAT-MODEL.md`](docs/THREAT-MODEL.md).

## Módulos

| Módulo | Caso | Serviço | Vulnerabilidade central |
|---|---|---|---|
| `modules/s3-bucket` | CLD-001 | S3 | Bucket público, sem criptografia/versionamento/logging |
| `modules/iam` | CLD-002 | IAM | Policy `Action:*`/`Resource:*`, access key estática |
| `modules/network-sg` | CLD-003 | EC2 SG | Ingress `0.0.0.0/0` em portas administrativas/DB |
| `modules/rds` | CLD-004 | RDS | Instância pública, sem criptografia, credenciais fracas |
| `modules/eks-logging` | CLD-005 | EKS | Logging de controle desabilitado, endpoint público irrestrito |

## Instalação

Pré-requisitos:

```bash
# Terraform >= 1.5
terraform -version

# Scanners de IaC
pip install checkov
# tfsec: https://aquasecurity.github.io/tfsec/latest/guides/installation/

# OPA / Conftest
brew install conftest        # macOS
# ou: https://www.conftest.dev/install/
```

Clone e prepare o repositório:

```bash
git clone https://github.com/<seu-usuario>/CLD-IAC-VULN-LAB.git
cd CLD-IAC-VULN-LAB
cp environments/vulnerable-stack/terraform.tfvars.example environments/vulnerable-stack/terraform.tfvars
cp environments/secure-stack/terraform.tfvars.example environments/secure-stack/terraform.tfvars
# edite os .tfvars com os IDs da sua VPC de laboratório
```

## Uso

```bash
# Inicializar e gerar plano do stack vulnerável
make init-vuln
make plan-vuln

# Rodar os scanners (gera relatórios em scans/sample-reports/)
make scan-vuln

# Validar com políticas OPA (deve falhar no stack vulnerável)
conftest test -p tests/policies environments/vulnerable-stack/plan.json

# Repita para o stack seguro — deve passar em todas as políticas
make init-secure
make plan-secure
conftest test -p tests/policies environments/secure-stack/plan.json
```

> `terraform apply` é deliberadamente **não documentado** como fluxo padrão
> neste README — o objetivo do laboratório é o *plano* e a *detecção
> estática*, não a infraestrutura rodando de fato.

## Estrutura de um caso

Cada caso `CLD-0XX` segue sempre a mesma estrutura de quatro peças:

```
modules/<recurso>/vulnerable/     -> Terraform inseguro, comentado explicando o "porquê"
modules/<recurso>/secure/         -> Terraform corrigido, comentado com as contramedidas
tests/policies/<caso>.rego        -> Política OPA que falha no vulnerável e passa no seguro
docs/remediation-reports/CLD-0XX-*.md -> Relatório: descrição, impacto, correção, validação
```

## Demonstração: detectando uma cadeia de ataque

O arquivo [`attack-chain-demo/DEMO.md`](attack-chain-demo/DEMO.md) conecta os
cinco casos isolados em uma cadeia de ataque realista — do reconhecimento de
um bucket público até a evasão de detecção em um cluster EKS sem
audit-logging — e mostra, estágio a estágio, qual scanner/política
interrompe aquele elo específico da cadeia.

## Testes

```bash
# Scanners de IaC
bash scans/run-checkov.sh
bash scans/run-tfsec.sh

# Políticas OPA/Conftest (ver tests/README.md)
conftest test -p tests/policies environments/vulnerable-stack/plan.json
conftest test -p tests/policies environments/secure-stack/plan.json
```

Resultado esperado: **19 falhas** no stack vulnerável (ver
`scans/sample-reports/checkov-vulnerable-report.json`) e **0 falhas** no
stack seguro.

## Estrutura do repositório

```
CLD-IAC-VULN-LAB/
├── README.md
├── LICENSE
├── Makefile
├── docs/
│   ├── ARCHITECTURE.md
│   ├── THREAT-MODEL.md
│   └── remediation-reports/
│       ├── CLD-001-s3-public-bucket.md
│       ├── CLD-002-iam-wildcard-policy.md
│       ├── CLD-003-sg-open-ingress.md
│       ├── CLD-004-rds-unencrypted-public.md
│       └── CLD-005-eks-logging-disabled.md
├── modules/
│   ├── s3-bucket/{vulnerable,secure}
│   ├── iam/{vulnerable,secure}
│   ├── network-sg/{vulnerable,secure}
│   ├── rds/{vulnerable,secure}
│   └── eks-logging/{vulnerable,secure}
├── environments/
│   ├── vulnerable-stack/
│   └── secure-stack/
├── scans/
│   ├── run-checkov.sh
│   ├── run-tfsec.sh
│   ├── checkov-baseline.yaml
│   └── sample-reports/
├── attack-chain-demo/
│   └── DEMO.md
└── tests/
    ├── README.md
    └── policies/*.rego
```

## Roadmap

- [ ] Adicionar caso CLD-006: NACLs permissivas / VPC Flow Logs desabilitados.
- [ ] Adicionar caso CLD-007: Lambda com variáveis de ambiente não criptografadas.
- [ ] Integração de CI (GitHub Actions) rodando checkov + tfsec + conftest em
      todo Pull Request, com comentário automático do diff de findings.
- [ ] Exportar relatórios em SARIF para integração com GitHub Code Scanning.
- [ ] Suporte a Azure (Terraform azurerm) como segundo provider do laboratório.
- [ ] Dashboard estático (GitHub Pages) consolidando o histórico de findings.

## Referências

- CIS Amazon Web Services Foundations Benchmark.
- CIS Amazon EKS Benchmark.
- OWASP Cloud-Native Application Security Top 10.
- MITRE ATT&CK for Cloud (Enterprise Matrix).
- [Checkov](https://www.checkov.io/) — documentação oficial.
- [tfsec](https://aquasecurity.github.io/tfsec/) — documentação oficial.
- [Open Policy Agent / Conftest](https://www.conftest.dev/).
- Bridgecrew (Terragoat) — referência conceitual de "IaC intencionalmente vulnerável".

---

*Projeto educacional criado com apoio do Claude (Anthropic) para fins de
estudo em Cloud Security / DevSecOps. Identificadores `CLD-0XX` usados como
convenção de rastreabilidade dos casos.*
