output "endpoint" {
  description = "Private PostgreSQL hostname"
  value       = aws_db_instance.main.address
}

output "port" {
  description = "PostgreSQL port"
  value       = aws_db_instance.main.port
}

output "master_user_secret_arn" {
  description = "Secrets Manager ARN for RDS-managed master credentials"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
