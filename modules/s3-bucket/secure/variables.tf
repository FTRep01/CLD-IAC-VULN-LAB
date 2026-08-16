variable "bucket_name" {
  description = "Nome (globalmente único) do bucket"
  type        = string
}

variable "allowed_role_arn" {
  description = "ARN da role de aplicação autorizada a acessar o bucket"
  type        = string
}
