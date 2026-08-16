# Stack de demonstração 100% vulnerável.
# Objetivo: laboratório para prática de ferramentas de scanning (Checkov, tfsec, OPA).
# NUNCA aplique este stack em uma conta AWS real de produção.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "s3_vulnerable" {
  source      = "../../modules/s3-bucket/vulnerable"
  bucket_name = "${var.project_prefix}-vuln-data"
}

module "iam_vulnerable" {
  source    = "../../modules/iam/vulnerable"
  role_name = "${var.project_prefix}-vuln-role"
}

module "sg_vulnerable" {
  source  = "../../modules/network-sg/vulnerable"
  sg_name = "${var.project_prefix}-vuln-sg"
  vpc_id  = var.vpc_id
}

module "rds_vulnerable" {
  source        = "../../modules/rds/vulnerable"
  db_identifier = "${var.project_prefix}-vuln-db"
}

module "eks_vulnerable" {
  source            = "../../modules/eks-logging/vulnerable"
  cluster_name      = "${var.project_prefix}-vuln-eks"
  cluster_role_arn  = var.eks_cluster_role_arn
  subnet_ids        = var.subnet_ids
}
