output "vpc_id" {
  description = "ID of the platform VPC."
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets where EKS workloads will run."
  value       = module.network.private_subnet_ids
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Private API endpoint of the EKS cluster."
  value       = module.eks.cluster_endpoint
}

output "ecr_repository_urls" {
  description = "ECR repository URLs keyed by team name."
  value = {
    for team_name, repository in module.ecr :
    team_name => repository.repository_url
  }
}

output "github_actions_role_arn" {
  description = "IAM role ARN to configure as a GitHub Actions repository variable."
  value       = module.github_actions_oidc.role_arn
}

output "artifact_bucket_name" {
  description = "Name of the private artifact storage bucket."
  value       = module.artifacts.bucket_name
}

output "database_endpoint" {
  description = "Private DNS address of the PostgreSQL database."
  value       = module.database.address
}

output "database_port" {
  description = "PostgreSQL listener port."
  value       = module.database.port
}

output "database_master_secret_arn" {
  description = "ARN of the RDS-managed master secret. Applications should use separate least-privilege credentials."
  value       = module.database.master_secret_arn
}