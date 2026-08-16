# CLD-005 — Cluster EKS sem logging de auditoria e endpoint público irrestrito

**Severidade:** Alta
**Módulo:** `modules/eks-logging`
**CWE relacionado:** CWE-778 (Insufficient Logging)
**Mapeamento:** CIS EKS Benchmark 3.1 / 2.1.1 · MITRE ATT&CK T1562.008 (Impair Defenses: Disable Cloud Logs)

## Descrição
O cluster EKS não habilita nenhum tipo de log de controle
(`enabled_cluster_log_types` ausente), o endpoint público aceita conexões
de `0.0.0.0/0` e não há criptografia adicional dos secrets do cluster.

## Impacto
- Ações administrativas e de autenticação no cluster (`kubectl exec`,
  criação de RBAC, etc.) não deixam rastro auditável, dificultando resposta
  a incidentes.
- Endpoint da API do Kubernetes exposto publicamente amplia a superfície
  de ataque.
- Secrets do Kubernetes armazenados apenas com a criptografia padrão do
  etcd gerenciado, sem camada adicional de KMS.

## Correção aplicada
1. `enabled_cluster_log_types` com todos os logs de controle: `api`,
   `audit`, `authenticator`, `controllerManager`, `scheduler`.
2. `public_access_cidrs` restrito a `corporate_cidrs` e
   `endpoint_private_access = true`, permitindo acesso interno via VPN/Direct Connect.
3. `encryption_config` com chave KMS dedicada para os secrets do cluster.
4. Upgrade da versão do control plane (1.27 → 1.29) para incluir patches
   de segurança mais recentes.

## Validação
- `checkov` (`CKV_AWS_58`, `CKV_AWS_39`): PASS.
- OPA (`tests/policies/eks_logging.rego`): PASS.

## Referências
- CIS Amazon EKS Benchmark, seções 2 e 3.
- AWS EKS Best Practices Guide — Security.
