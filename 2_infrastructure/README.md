# Infrastructure

This folder contains Terraform modules for the proposed multi-tenant AWS platform.

The configuration includes:

- A VPC across three Availability Zones
- A shared Amazon EKS cluster and worker nodes
- Team namespaces with access and network controls
- IAM roles for teams and GitHub Actions
- Per-team Amazon ECR repositories
- A private S3 artifact bucket
- A private, Multi-AZ PostgreSQL RDS instance

## Terraform layout

- `main.tf` composes the infrastructure modules.
- `variables.tf` defines platform and database settings.
- `outputs.tf` lists useful resource identifiers and endpoints.
- `providers.tf` configures the AWS provider and region.
- `modules/network` creates the VPC and subnets.
- `modules/eks` creates the shared Kubernetes cluster and node security group.
- `modules/ecr` creates a container repository for each team.
- `modules/github_actions_oidc` creates the GitHub OIDC provider and ECR-push role.
- `modules/s3` creates private artifact storage.
- `modules/rds` creates the PostgreSQL database, private subnet group, and restricted security group.
- `terraform.tfvars.example` shows team role ARN placeholders. Replace them before applying if team access is configured.

## S3 artifact bucket

Terraform names the bucket using the project, environment, and AWS account ID. The bucket blocks public access, enforces bucket-owner object ownership, enables versioning, encrypts objects with S3-managed keys, and denies requests that do not use TLS. Noncurrent object versions expire after 90 days, and incomplete multipart uploads are aborted after 7 days. The bucket is not force-deleted. Workload IAM permissions to read or write artifacts must be granted separately to the appropriate workload roles.

## RDS PostgreSQL

The database runs in the private subnets, uses `db.t4g.medium` with 100 GiB of gp3 storage per DB instance, and is Multi-AZ by default. Automated backups are retained for 7 days, storage is encrypted, and PostgreSQL logs are exported to CloudWatch Logs. Public access is disabled. Its security group accepts TCP port 5432 only from the EKS node security group.

RDS generates and manages the administrator password in AWS Secrets Manager. Terraform exposes only the secret ARN, not the password. Applications should not use the administrator credentials. Create a separate database/user and secret for each team, then grant each workload access only to its own credentials. That tenant-level database and IAM provisioning is a follow-on step; the shared instance and network boundary are implemented here.

Deletion protection is enabled, and Terraform requests a final snapshot if the DB instance is destroyed. For an intentional cleanup, first review the data-retention requirement, then disable deletion protection and choose a unique final snapshot identifier.

The cost estimate in `1_platform_design/architecture.md` assumes 100 GiB of provisioned RDS storage. Multi-AZ storage is billed for the primary and standby, or approximately 200 GiB total. S3 cost depends on actual stored data, requests, and retained versions.

## Capacity and scaling

Each team namespace has a CPU request quota of up to 4 CPUs and a CPU limit quota of up to 8 CPUs. These are per-team ceilings, not reserved capacity or a guarantee that every team can use its full quota at the same time.

The EKS node group starts with 3 `m6i.large` nodes and has a maximum of 6. Each node has 2 vCPUs, so that is 6 vCPUs at the starting size and 12 vCPUs at the maximum, before Kubernetes and system overhead. The node group limits alone do not trigger automatic scaling. The Cluster Autoscaler configuration is included in Kubernetes manifests, but it will scale nodes only after the cluster and autoscaler are deployed and its AWS permissions are active. Pods that cannot fit may remain pending until then.