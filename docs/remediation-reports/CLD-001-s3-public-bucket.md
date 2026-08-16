# CLD-001 — Bucket S3 público e sem criptografia

**Severidade:** Crítica
**Módulo:** `modules/s3-bucket`
**CWE relacionado:** CWE-732 (Incorrect Permission Assignment)
**Mapeamento:** CIS AWS Foundations 2.1.1 / 2.1.2 · OWASP Cloud-Native Top 10 CCC-02

## Descrição
O bucket é criado com ACL `public-read-write`, sem `public_access_block`,
sem criptografia server-side e sem versionamento ou logging de acesso.
Qualquer pessoa na internet pode ler, sobrescrever ou apagar objetos.

## Evidência (Terraform plan)
```
+ resource "aws_s3_bucket_acl" "this" {
    + acl = "public-read-write"
  }
+ resource "aws_s3_bucket_public_access_block" "this" {
    + block_public_acls       = false
    + block_public_policy     = false
    + ignore_public_acls      = false
    + restrict_public_buckets = false
  }
```

## Impacto
- Vazamento de dados (leitura pública).
- Adulteração/exclusão de objetos por terceiros.
- Possível uso do bucket para hospedar conteúdo malicioso (defacement, phishing).

## Correção aplicada
1. `aws_s3_bucket_public_access_block` com todos os 4 controles em `true`.
2. Remoção da ACL pública (bucket passa a usar apenas bucket policy).
3. Criptografia SSE-KMS com rotação de chave habilitada.
4. Versionamento habilitado (proteção contra exclusão/ransomware).
5. Logging de acesso direcionado a bucket dedicado.
6. Bucket policy com `Deny` explícito para requisições sem TLS e `Allow`
   restrito a uma role de aplicação específica.

## Validação
- `checkov`: 0 falhas relacionadas a S3 no stack seguro.
- `tfsec`: regra `aws-s3-block-public-acls` e `aws-s3-enable-bucket-encryption` OK.
- OPA (`tests/policies/s3_public_access.rego`): PASS.

## Referências
- CIS AWS Foundations Benchmark, seção 2.1.
- AWS Well-Architected — Security Pillar, "Protecting Data at Rest".
