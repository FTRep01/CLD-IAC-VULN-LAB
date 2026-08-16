variable "region" {
  type    = string
  default = "us-east-1"
}

variable "project_prefix" {
  type    = string
  default = "cld-lab"
}

variable "vpc_id"              { type = string }
variable "vpc_cidr"            { type = string }
variable "alb_sg_id"           { type = string }
variable "subnet_ids"          { type = list(string) }
variable "db_subnet_group_name" { type = string }
variable "eks_cluster_role_arn" { type = string }
variable "log_group_arn"        { type = string }

variable "corporate_cidrs" {
  type        = list(string)
  description = "CIDRs corporativos autorizados a administração/bastion"
}
