# Infrastructure

This folder contains Terraform modules and Kubernetes manifests for the proposed multi-tenant AWS platform.

The configuration includes a VPC across three Availability Zones, shared EKS, team namespaces and NetworkPolicies, per-team ECR repositories, GitHub OIDC publishing, private S3 artifact storage, private Multi-AZ PostgreSQL, and per-team EKS Pod Identity roles.

## Terraform modules

- `modules/network`: VPC, public and private subnets, NAT gateways.
- `modules/eks`: shared EKS cluster, managed nodes, cluster autoscaler IAM, and node security group output.
- `modules/ecr`: one encrypted, immutable-tag repository per team.
- `modules/github_actions_oidc`: GitHub OIDC provider and ECR push role restricted to this repository's `main` branch.
- `modules/s3`: private, encrypted, versioned artifact bucket.
- `modules/rds`: private, encrypted, Multi-AZ PostgreSQL instance and database security group.
- `modules/tenant_workload_access`: one Pod Identity role and empty database secret per team. Each role is associated only with that team's `app` service account, can list/read/write only its S3 prefix, and can read only its own database secret.

## Artifact storage and workload permissions

The S3 bucket blocks public access, enforces bucket-owner object ownership, enables versioning, encrypts with S3-managed keys, and denies requests that do not use TLS. Incomplete multipart uploads are aborted after 7 days and noncurrent versions expire after 90 days. The bucket is not force-deleted.

Each team uses a prefix (`team-a/` or `team-b/`). EKS Pod Identity provides temporary AWS credentials to the team's `app` service account. The associated IAM policy allows `ListBucket` only for that prefix and object reads/writes only below it. It does not grant bucket-wide listing, deletion, or access to another team's prefix. The workload associations and service accounts are defined in Terraform and Kubernetes manifests; an application Deployment must set `serviceAccountName: app` to use them.

## RDS PostgreSQL and tenant database credentials

The shared database uses private subnets, `db.t4g.medium`, 100 GiB of gp3 storage per DB instance, Multi-AZ, 7-day automated backups, encryption at rest, and PostgreSQL log exports. Public access is disabled. Its security group accepts TCP 5432 from the EKS node security group, while each namespace NetworkPolicy further limits egress to the RDS subnet CIDRs.

RDS manages the administrator password in Secrets Manager. Terraform creates an empty connection secret for each team and grants each team's Pod Identity role `secretsmanager:GetSecretValue` only on its own secret. The secret is intentionally created without a value; no password is stored in Terraform state or Git.

After deploying the database, run `database/tenant-bootstrap.sql` once from a secured host with private network access. Supply generated team passwords as psql variables from a secure process. Store each connection document (`engine`, `host`, `port`, `dbname`, `username`, and `password`) in the matching team secret in Secrets Manager. Apps fetch that secret using the AWS SDK with their Pod Identity role. Do not use the RDS administrator secret from application pods. Team databases share the same RDS instance and its compute capacity, so this provides logical data separation, not dedicated database infrastructure.

Deletion protection is enabled, and Terraform requests a final snapshot if the RDS instance is destroyed. For intentional cleanup, first review data retention, disable deletion protection, and use a unique final snapshot identifier.

## Network policy paths

Team policies permit same-namespace traffic, DNS, telemetry to the `observability` namespace on TCP 4317/4318, and PostgreSQL egress to the three private subnet CIDRs defined in `modules/network/main.tf`. The RDS security group provides the second network boundary. The ingress policy expects the ingress controller to run in `ingress-system`; change that namespace selector if the deployed controller uses another namespace.

## Cost and scaling

The estimate in `../1_platform_design/architecture.md` assumes 100 GiB provisioned RDS storage. Multi-AZ storage is billed for the primary and standby, or about 200 GiB total. S3 costs vary with stored data, requests, and retained object versions.

Each team namespace has a CPU request quota up to 4 CPUs and a CPU limit quota up to 8 CPUs. These are ceilings, not reserved capacity. The node group starts with 3 `m6i.large` nodes and has a maximum of 6 (6 to 12 raw vCPUs before system overhead). Cluster Autoscaler configuration is included; it scales only after EKS and its AWS permissions are deployed.

## Assessment deployment notes

### GitOps application deployment

After infrastructure is deployed and the GitHub role is configured, run **Build, check, and push demo image** from the `main` branch. The workflow builds and health-checks the demo image, pushes a unique tag to each team's ECR repository, updates both team Deployment manifests, and commits those manifest changes to `main` using the workflow token. The workflow has `contents: write` permission for this commit. Because the trigger is `workflow_dispatch` only, the workflow's own commit does not start another run.

The Argo CD root Application is configured for automated sync, pruning, and self-healing. Bootstrap Argo CD only after the first successful workflow run has replaced the `PLACEHOLDER` image values. Argo CD then reads the committed tags and applies the team Deployments and Services. Repository branch protection must permit the workflow token to push to `main`; if direct pushes are blocked, change this step to open a pull request and merge it before Argo CD syncs.

This repository describes and configures the platform; it does not deploy AWS resources. AWS costs begin only if infrastructure is applied. The GitHub Actions workflow is manual-only and needs the deployed ECR repositories, the Terraform GitHub role output in repository variable `AWS_ROLE_ARN`, and—if New Relic run reporting is wanted—the New Relic account variable and license-key secret. Keep actual credentials out of Git.
