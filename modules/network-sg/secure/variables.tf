variable "sg_name"         { type = string }
variable "vpc_id"          { type = string }
variable "vpc_cidr"        { type = string }
variable "alb_sg_id"       { type = string }
variable "corporate_cidrs" {
  type        = list(string)
  description = "Lista de CIDRs corporativos autorizados a administrar via SSH/bastion"
}
