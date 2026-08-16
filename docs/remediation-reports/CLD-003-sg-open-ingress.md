# CLD-003 — Security Group com ingress irrestrito (0.0.0.0/0)

**Severidade:** Alta
**Módulo:** `modules/network-sg`
**CWE relacionado:** CWE-284 (Improper Access Control)
**Mapeamento:** CIS AWS Foundations 5.2/5.3 · MITRE ATT&CK T1190 (Exploit Public-Facing Application)

## Descrição
O Security Group original libera SSH (22), Postgres (5432) e o intervalo
completo de portas TCP (0–65535) para `0.0.0.0/0`, expondo administração e
banco de dados diretamente à internet.

## Impacto
- Superfície de ataque massiva para brute-force, exploração de CVEs em
  serviços expostos e varredura de portas.
- Banco de dados acessível diretamente, contornando a camada de aplicação.

## Correção aplicada
1. Segmentação em três Security Groups: `bastion`, `app` e `database`.
2. SSH restrito a `corporate_cidrs` (lista explícita de IPs corporativos),
   apenas no SG do bastion — recomenda-se migrar para AWS SSM Session Manager.
3. SG de aplicação aceita apenas HTTPS (443) originado do SG do ALB.
4. SG de banco de dados aceita tráfego apenas do SG de aplicação
   (referência por `security_groups`, não por CIDR).
5. Egress restrito ao CIDR interno da VPC no SG de aplicação.

## Validação
- `tfsec` (`aws-vpc-no-public-ingress-sgr`): PASS.
- OPA (`tests/policies/sg_open_ingress.rego`): PASS.

## Referências
- CIS AWS Foundations Benchmark, seção 5.
- AWS Security Reference Architecture — segmentação de rede.
