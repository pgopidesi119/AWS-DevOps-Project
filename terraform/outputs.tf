output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "application_url" {
  description = "Application URL using the default CloudFront hostname"
  value       = "https://${module.edge.cloudfront_domain_name}"
}

output "database_endpoint" {
  description = "Private PostgreSQL endpoint (without port)"
  value       = module.database.endpoint
}

output "database_port" {
  description = "PostgreSQL port"
  value       = module.database.port
}

output "database_secret_arn" {
  description = "Secrets Manager ARN containing the generated database credentials"
  value       = module.database.master_user_secret_arn
}
