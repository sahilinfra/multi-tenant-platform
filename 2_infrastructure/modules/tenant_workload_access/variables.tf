variable "project_name" {
  description = "Project name used in IAM and secret names."
  type        = string
}

variable "environment" {
  description = "Environment name used in IAM and secret names."
  type        = string
}

variable "team_name" {
  description = "Tenant namespace and S3 prefix for this workload."
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster associated with the workload role."
  type        = string
}

variable "aws_region" {
  description = "AWS region containing the EKS cluster and artifact bucket."
  type        = string
}

variable "service_account_name" {
  description = "Kubernetes service account that receives the workload role."
  type        = string
  default     = "app"
}

variable "artifact_bucket_arn" {
  description = "ARN of the shared artifact bucket."
  type        = string
}
