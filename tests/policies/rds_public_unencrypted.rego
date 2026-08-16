package terraform.cld004

# CLD-004: falha se o RDS for público OU não estiver criptografado.

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_db_instance"
  resource.change.after.publicly_accessible == true
  msg := sprintf("CLD-004: %s é publicamente acessível", [resource.address])
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_db_instance"
  resource.change.after.storage_encrypted == false
  msg := sprintf("CLD-004: %s não está criptografado em repouso", [resource.address])
}
