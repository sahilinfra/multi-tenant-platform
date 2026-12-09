variable "repository_owner" {
  description = "GitHub account or organization that owns the repository."
  type        = string
}

variable "repository_name" {
  description = "GitHub repository allowed to assume this role."
  type        = string
}

variable "branch_name" {
  description = "Git branch allowed to assume this role."
  type        = string
  default     = "main"
}

variable "ecr_repository_arns" {
  description = "ECR repositories this GitHub Actions role may push images to."
  type        = map(string)
}
