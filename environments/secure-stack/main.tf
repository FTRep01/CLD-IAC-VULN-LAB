# Stack corrigido (hardened) — versão remediada de vulnerable-stack.
# Cada módulo aqui corresponde 1:1 ao caso vulnerável, ver docs/remediation-reports/.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.region
}

module "s3_secure" {
  source            = "../../modules/s3-bucket/secure"
  bucket_name       = "${var.project_prefix}-secure-data"
  allowed_role_arn  = module.iam_secure.role_arn
}

module "iam_secure" {
  source          = "../../modules/iam/secure"
  role_name       = "${var.project_prefix}-secure-role"
  app_bucket_arn  = "arn:aws:s3:::${var.project_prefix}-secure-data"
  log_group_arn   = var.log_group_arn
  region          = var.region
}

module "sg_secure" {
  source          = "../../modules/network-sg/secure"
  sg_name         = "${var.project_prefix}-secure-sg"
  vpc_id          = var.vpc_id
  vpc_cidr        = var.vpc_cidr
  alb_sg_id       = var.alb_sg_id
  corporate_cidrs = var.corporate_cidrs
}

module "rds_secure" {
  source                = "../../modules/rds/secure"
  db_identifier         = "${var.project_prefix}-secure-db"
  db_sg_id              = module.sg_secure.database_sg_id
  db_subnet_group_name  = var.db_subnet_group_name
}

module "eks_secure" {
  source            = "../../modules/eks-logging/secure"
  cluster_name      = "${var.project_prefix}-secure-eks"
  cluster_role_arn  = var.eks_cluster_role_arn
  subnet_ids        = var.subnet_ids
  corporate_cidrs   = var.corporate_cidrs
}
