output "eks" {
  value = {
    cluster_name        = module.eks_cluster.cluster_name
    cluster_endpoint    = module.eks_cluster.cluster_endpoint
    node_group_name     = module.eks_cluster.node_group_name
    vpc_id              = module.eks_network.vpc_id
    ecr_repository_urls = module.eks_registry.repository_urls
    kubeconfig_command  = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks_cluster.cluster_name}"
  }
}
