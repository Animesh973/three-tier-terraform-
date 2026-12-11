output "db_endpoint" {
  description = "RDS database endpoint"
  value       = aws_db_instance.this.endpoint
}

output "master_user_secret_arn" {
  description = "ARN of the RDS managed master user secret"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}