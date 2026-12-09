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

## Capacity and scaling

Each team namespace has a CPU request quota of up to 4 CPUs and a CPU limit quota of up to 8 CPUs. These are per-team ceilings, not reserved capacity or a guarantee that every team can use its full quota at the same time.

The EKS node group starts with 3 `m6i.large` nodes and has a maximum of 6. Each node has 2 vCPUs, so that is 6 vCPUs at the starting size and 12 vCPUs at the maximum, before Kubernetes and system overhead. The node group limits alone do not trigger automatic scaling. Until a node autoscaler is configured, the group will not automatically grow when workloads need more capacity. Pods that cannot fit may remain pending.