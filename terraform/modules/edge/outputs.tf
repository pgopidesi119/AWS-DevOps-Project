output "alb_security_group_id" {
  description = "Security group ID used by the public ALB"
  value       = aws_security_group.alb.id
}

output "cloudfront_domain_name" {
  description = "Default CloudFront distribution hostname"
  value       = aws_cloudfront_distribution.main.domain_name
}
