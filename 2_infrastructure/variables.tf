variable "aws_region" {
  description = "AWS region for the platform."
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Name used to identify this project."
  type        = string
  default     = "multi-tenant-platform"
}

variable "environment" {
  description = "Environment name used in resource tags."
  type        = string
  default     = "assessment"
}

variable "vpc_cidr" {
  description = "IP address range for the platform VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "team_role_arns" {
  description = "Existing IAM role ARNs for engineering teams."
  type        = map(string)
  default     = {}
}

variable "team_names" {
  description = "Teams that receive a dedicated ECR repository."
  type        = set(string)
  default     = ["team-a", "team-b"]
}

variable "database_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "platform"
}

variable "database_master_username" {
  description = "Administrative PostgreSQL username. Its password is managed by RDS in Secrets Manager."
  type        = string
  default     = "platform_admin"
}

variable "database_instance_class" {
  description = "RDS PostgreSQL instance class."
  type        = string
  default     = "db.t4g.medium"
}

variable "database_allocated_storage_gb" {
  description = "Provisioned storage per RDS DB instance in GiB."
  type        = number
  default     = 100
}

variable "database_multi_az" {
  description = "Whether RDS uses a Multi-AZ standby."
  type        = bool
  default     = true
}

variable "database_backup_retention_days" {
  description = "Number of days to retain automated RDS backups."
  type        = number
  default     = 7
}