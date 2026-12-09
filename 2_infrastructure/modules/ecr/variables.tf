variable "repository_name" {
  description = "Unique ECR repository name for a team application."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+([._/-][a-z0-9]+)*$", var.repository_name)) && length(var.repository_name) <= 256
    error_message = "Use a lowercase ECR repository name with letters, numbers, periods, underscores, hyphens, or slashes; maximum 256 characters."
  }
}