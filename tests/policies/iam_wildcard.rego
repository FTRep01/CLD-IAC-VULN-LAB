package terraform.cld002

# CLD-002: falha se qualquer policy IAM conceder Action:* + Resource:*

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_iam_role_policy"
  policy := json.unmarshal(resource.change.after.policy)
  statement := policy.Statement[_]
  statement.Action == "*"
  statement.Resource == "*"
  msg := sprintf("CLD-002: policy administrativa total em %s", [resource.address])
}
