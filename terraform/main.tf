terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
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

data "aws_eks_cluster" "main" {
  name = module.eks.cluster_name
}

data "aws_eks_cluster_auth" "main" {
  name = module.eks.cluster_name
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.main.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.main.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.main.token
}

provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.main.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.main.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.main.token
  }
}

module "vpc" {
  source = "./modules/vpc"

  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  private_subnet_cidrs = var.private_subnet_cidrs
  public_subnet_cidrs  = var.public_subnet_cidrs
  cluster_name         = var.cluster_name
}

module "eks" {
  source = "./modules/eks"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.private_subnet_ids
  node_groups     = var.node_groups
}

resource "helm_release" "ingress_nginx" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  version          = "4.12.1"
  namespace        = "ingress-nginx"
  create_namespace = true
  timeout          = 600

  values = [yamlencode({
    controller = {
      replicaCount = 2
      ingressClass = "nginx"
      ingressClassResource = {
        name    = "nginx"
        default = true
      }
      metrics = {
        enabled = true
      }
      service = {
        type = "NodePort"
        nodePorts = {
          http  = 30080
          https = 30443
        }
      }
    }
  })]

  depends_on = [module.eks]
}

resource "aws_vpc_security_group_ingress_rule" "ingress_controller" {
  security_group_id            = module.eks.cluster_security_group_id
  referenced_security_group_id = module.edge.alb_security_group_id
  description                  = "Allow the public ALB to reach the NGINX ingress controller"
  from_port                    = 30080
  to_port                      = 30080
  ip_protocol                  = "tcp"
}

module "edge" {
  source = "./modules/edge"

  name                 = var.cluster_name
  vpc_id               = module.vpc.vpc_id
  public_subnet_ids    = module.vpc.public_subnet_ids
  node_group_asg_names = module.eks.node_group_autoscaling_group_names
  origin_verify_header = random_password.origin_verify.result
}

resource "random_password" "origin_verify" {
  length  = 32
  special = false
}

module "database" {
  source = "./modules/database"

  name                      = var.cluster_name
  vpc_id                    = module.vpc.vpc_id
  private_subnet_ids        = module.vpc.private_subnet_ids
  allowed_security_group_id = module.eks.cluster_security_group_id
  database_name             = var.database_name
  instance_class            = var.database_instance_class
  deletion_protection       = var.database_deletion_protection
}
