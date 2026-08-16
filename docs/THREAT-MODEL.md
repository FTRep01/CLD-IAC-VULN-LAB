# Threat Model (resumo) — CLD-IAC-VULN-LAB

Modelagem simplificada usando STRIDE, focada nos cinco casos do laboratório.

| Ameaça (STRIDE)          | Caso     | Cenário |
|---------------------------|----------|---------|
| **S**poofing               | CLD-002  | Uso de access key estática vazada para se passar pela aplicação legítima |
| **T**ampering               | CLD-001  | Objetos no bucket público são adulterados por terceiros |
| **R**epudiation             | CLD-005  | Ausência de audit log no EKS impede provar quem executou uma ação |
| **I**nformation Disclosure  | CLD-001, CLD-004 | Leitura pública do bucket e do RDS |
| **D**enial of Service       | CLD-003  | Portas abertas amplificam superfície para ataques de exaustão |
| **E**levation of Privilege  | CLD-002  | Policy wildcard permite virar administrador da conta a partir de qualquer workload |

## Premissas
- Atacante externo, sem acesso prévio à conta AWS (modelo "internet-facing").
- Objetivo: exfiltração de dados e/ou persistência não detectada.
- Ambiente de laboratório — sem dados reais de clientes.

## Fora de escopo
- Ataques físicos, engenharia social e supply chain de dependências do
  Terraform (cobertos em outro projeto).
- Configuração de WAF/DDoS na borda (foco aqui é IaC misconfiguration).
