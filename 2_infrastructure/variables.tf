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