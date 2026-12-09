# Infrastructure

This folder contains Terraform examples for the proposed multi-tenant AWS platform.

The planned infrastructure includes:

- A VPC across three Availability Zones
- A shared Amazon EKS cluster and worker nodes
- Team namespaces with access and network controls
- IAM roles for the platform and GitHub Actions
- Amazon ECR for container images
- Amazon RDS and Amazon S3 examples

## Files

- `versions.tf` defines the Terraform and provider versions.
- `providers.tf` configures the AWS provider and region.
- `variables.tf` defines configurable values.
- `main.tf` contains the infrastructure resources.
- `outputs.tf` lists useful values produced by Terraform.
- `terraform.tfvars.example` shows example variable values without secrets.