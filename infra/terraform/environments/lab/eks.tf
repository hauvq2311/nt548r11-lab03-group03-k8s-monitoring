# Lab 3: guestbook microservices + Kubernetes monitoring on Amazon EKS.
# Provisions only the EKS VPC, EKS cluster (t3.large workers), and ECR repositories.

data "aws_caller_identity" "current" {}

locals {
  # AWS Academy blocks iam:CreateRole, so EKS and its nodes use the pre-created LabRole
  lab_role_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/LabRole"
  eks_name     = "${var.name}-eks"
  eks_tags     = merge(var.tags, var.eks_tags)
}

module "eks_network" {
  source               = "../../modules/network"
  name                 = local.eks_name
  vpc_cidr             = var.eks_vpc_cidr
  availability_zones   = var.eks_availability_zones
  public_subnet_cidrs  = var.eks_public_subnet_cidrs
  private_subnet_cidrs = var.eks_private_subnet_cidrs
  public_subnet_tags = {
    "kubernetes.io/role/elb"                        = "1"
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  }
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb"               = "1"
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  }
  tags = local.eks_tags
}

module "eks_cluster" {
  source              = "../../modules/cluster"
  name                = var.eks_cluster_name
  kubernetes_version  = var.eks_cluster_version
  cluster_role_arn    = local.lab_role_arn
  node_role_arn       = local.lab_role_arn
  subnet_ids          = concat(module.eks_network.public_subnet_ids, module.eks_network.private_subnet_ids)
  node_subnet_ids     = module.eks_network.private_subnet_ids
  node_instance_types = var.eks_node_instance_types
  tags                = local.eks_tags

  # Nodes need the NAT route in place before they can join the cluster
  depends_on = [module.eks_network]
}

module "eks_registry" {
  source       = "../../modules/registry"
  namespace    = "guestbook"
  repositories = ["web", "gateway", "entry-service", "like-service"]
  tags         = local.eks_tags
}
