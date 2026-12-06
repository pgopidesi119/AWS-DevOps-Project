output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "cluster_security_group_id" {
  description = "EKS cluster security group attached to worker nodes"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "node_group_autoscaling_group_names" {
  description = "Auto Scaling groups backing the managed node groups"
  value = flatten([
    for node_group in aws_eks_node_group.main :
    [for autoscaling_group in node_group.resources[0].autoscaling_groups : autoscaling_group.name]
  ])
}
