output "identifier" {
  description = "RDS instance identifier."
  value       = aws_db_instance.this.identifier
}

output "address" {
  description = "Private DNS address of the PostgreSQL instance."
  value       = aws_db_instance.this.address
}

output "port" {
  description = "PostgreSQL listener port."
  value       = aws_db_instance.this.port
}

output "master_secret_arn" {
  description = "ARN of the RDS-managed master credential secret in Secrets Manager. Do not use this as an application credential."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
