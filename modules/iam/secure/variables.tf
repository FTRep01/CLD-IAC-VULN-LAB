variable "role_name" {
  type = string
}

variable "app_bucket_arn" {
  type = string
}

variable "log_group_arn" {
  type = string
}

variable "region" {
  type    = string
  default = "us-east-1"
}
