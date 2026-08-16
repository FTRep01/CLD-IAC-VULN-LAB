package terraform.cld001

# CLD-001: falha se o bloqueio de acesso público do S3 não estiver
# totalmente habilitado. Rodar com: conftest test -p tests/policies <plan.json>

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_s3_bucket_public_access_block"
  resource.change.after.block_public_acls == false
  msg := sprintf("CLD-001: bucket público permitido em %s", [resource.address])
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_s3_bucket_acl"
  resource.change.after.acl == "public-read-write"
  msg := sprintf("CLD-001: ACL pública de leitura/escrita em %s", [resource.address])
}
