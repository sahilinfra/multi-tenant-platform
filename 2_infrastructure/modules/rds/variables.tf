variable "project_name" {
  description = "Project name used in RDS resource names."
  type        = string
}

variable "environment" {
  description = "Environment name used in RDS resource names."
  type        = string
}

variable "vpc_id" {
  description = "VPC where the database will run."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for the database subnet group."
  type        = list(string)
}

variable "eks_node_security_group_id" {
  description = "EKS node security group allowed to connect to PostgreSQL."
  type        = string
}

variable "database_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "platform"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9]{0,62}$", var.database_name))
    error_message = "The database name must start with a letter and contain only letters and numbers, up to 63 characters."
  }
}

variable "master_username" {
  description = "Administrative PostgreSQL username. Its password is managed by RDS in Secrets Manager."
  type        = string
  default     = "platform_admin"
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.medium"
}

variable "allocated_storage_gb" {
  description = "Provisioned storage per RDS DB instance in GiB. Multi-AZ storage is billed for the standby as well."
  type        = number
  default     = 100
}

variable "multi_az" {
  description = "Whether to create a synchronous standby in another Availability Zone."
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "Number of days to retain automated backups."
  type        = number
  default     = 7
}
