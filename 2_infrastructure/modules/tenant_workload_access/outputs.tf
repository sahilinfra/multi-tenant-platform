output "role_arn" {
  description = "IAM role associated with this tenant's workload service account."
  value       = aws_iam_role.workload.arn
}

output "database_secret_arn" {
  description = "Empty Secrets Manager secret to populate after creating this tenant's database user."
  value       = aws_secretsmanager_secret.database_credentials.arn
}
