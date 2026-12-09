# Multi-Tenant Application Platform

## 1. Purpose

This document describes a shared AWS platform for engineering teams to deploy and monitor containerized applications.

## 2. Scope and assumptions

- The platform is designed for 20 teams initially and can grow to 50 or more.
- The platform runs in AWS eu-central-1.
- The design uses one shared Amazon EKS cluster.
- Each team deploys its applications into its own Kubernetes namespace.
- The manual GitHub Actions workflow builds and health-checks a demo container image, pushes a team-tagged image to Amazon ECR, and commits the new image tags to the team deployment manifests in GitHub. Argo CD automatically syncs those manifests to the corresponding EKS namespaces.
- OpenTelemetry collects telemetry and sends it to New Relic.
- This repository is just for the assessment, it does not represent a deployed production environment.

## 3. High-level architecture

```mermaid
flowchart TB
    Team["Engineering teams"]
    Client["Application users"]
    Repo["GitHub application repositories"]
    Actions["GitHub Actions<br/>build and test"]
    Manifests["Deployment manifests<br/>in GitHub"]
    NewRelic["New Relic"]

    subgraph AWS["AWS eu-central-1"]
        IAM["AWS IAM role<br/>trusted through OIDC"]
        ECR["Amazon ECR<br/>container images"]
        S3["Amazon S3<br/>private artifact storage"]

        subgraph VPC["VPC across three Availability Zones"]
            ALB["Application Load Balancer"]
            RDS["Amazon RDS<br/>shared compute; separate team databases"]

            subgraph EKS["Shared Amazon EKS cluster"]
                ArgoCD["Argo CD<br/>syncs deployments"]
                Ingress["Ingress controller"]
                Nodes["EKS worker nodes"]
                PodIdentity["EKS Pod Identity<br/>team workload roles"]

                subgraph Namespaces["Team namespaces"]
                    AppA["Team A Deployment and Pods"]
                    AppB["Team B Deployment and Pods"]
                end

                Collector["OpenTelemetry Collector"]
            end
        end
    end

    Team --> Repo
    Repo --> Actions

    Actions -- "assumes role through OIDC" --> IAM
    Actions -- "pushes image using temporary credentials" --> ECR
    IAM -. "grants permission to push images" .-> ECR

    Actions -- "updates image tag" --> Manifests
    Manifests -- "GitOps configuration" --> ArgoCD
    ArgoCD -- "applies deployment spec" --> AppA
    ArgoCD -- "applies deployment spec" --> AppB

    ECR -- "worker node pulls image" --> Nodes
    Nodes -- "runs pods" --> AppA
    Nodes -- "runs pods" --> AppB

    Client --> ALB
    ALB --> Ingress
    Ingress --> AppA
    Ingress --> AppB

    AppA --> RDS
    AppB --> RDS
    AppA --> PodIdentity
    AppB --> PodIdentity
    PodIdentity --> S3
    PodIdentity --> Secrets["AWS Secrets Manager<br/>one database secret per team"]
    AppA --> Collector
    AppB --> Collector
    Collector --> NewRelic
```

**SVG diagram:** [architecture.svg](architecture.svg)

## 4. Tenant isolation and security

### Identity and access

- Engineers authenticate through the organization's identity provider and receive access through AWS IAM Identity Center.
- Human access to Kubernetes is granted through EKS access controls and Kubernetes RBAC.
- Each team receives permissions only for its own namespace. Platform administrators receive separate, elevated access.
- GitHub Actions authenticates to AWS through OIDC using a role restricted to the approved repository and branch. The role can publish images to ECR. Argo CD applies approved deployment manifests with Kubernetes RBAC permissions scoped to team namespaces.
- Workloads use EKS Pod Identity roles bound to team-specific `app` service accounts. Each role is limited to its team S3 prefix and database secret. AWS credentials are not stored in container images.

### Workload and network isolation

- Each team has a separate Kubernetes namespace.
- Kubernetes RBAC controls which users and deployment roles can access each namespace.
- Network policies restrict traffic between namespaces. By default, team workloads cannot communicate across namespaces, required connections are allowed explicitly.
- Resource quotas and container resource limits help prevent one team's workloads from using all available cluster capacity.
- Workloads follow Kubernetes restricted pod security settings, including running as non-root and avoiding privileged containers.

### Data and secrets

- Secrets are stored in AWS Secrets Manager and retrieved by authorized workloads. They are not committed to GitHub. Each team has an isolated S3 prefix and Pod Identity role limited to that prefix.
- Connections to applications and databases use encryption in transit, stored data uses encryption at rest.
- Terraform creates a shared private PostgreSQL RDS instance, an RDS-managed administrator secret, and an empty Secrets Manager secret for each team. The included one-time SQL bootstrap script creates a separate database and login for Team A and Team B. A secured operator must run that script from inside the VPC, then populate each team's secret; application workloads receive access only to their own secret. The shared RDS instance still shares compute and failure domain across teams.
- Teams with stricter isolation requirements can use dedicated databases or other dedicated resources.

### Image and deployment security

- GitHub Actions builds and health-checks the demo image before publishing it to each team's ECR repository. After both pushes succeed, it commits the image tags to the matching deployment manifests. The workflow is manually triggered and restricted to `main`.
- AWS access for the pipeline uses short-lived OIDC credentials instead of saved AWS access keys.
- Only approved deployment roles can update workloads in team namespaces.

## 5. Scalability: 20 to 50+ teams

The platform starts with one shared EKS cluster and a namespace for each team. As teams and workloads grow:

- A repeatable onboarding process creates each team's namespace, RBAC permissions, network policies, resource quotas, and monitoring labels.
- Kubernetes Horizontal Pod Autoscaler can add application pods when demand increases.
- Cluster Autoscaler or Karpenter can add worker nodes when the cluster needs more capacity.
- Node groups can be separated by workload type, such as general applications and memory-intensive applications.
- Resource quotas and usage dashboards help see which teams need more capacity and help prevent noisy-neighbor problems.
- Infrastructure and onboarding should be managed through version-controlled Terraform and reusable templates.

A shared cluster is a practical starting point for 20 to 50 teams, but it has limits. The platform team should review cluster capacity, operational load, and security needs as adoption grows. Teams with stricter isolation or compliance requirements may need a dedicated cluster or account.

## 6. Design decisions and trade-offs

### One shared EKS cluster

A shared cluster gives the platform team one place to manage and update, and avoids the cost of running a separate cluster for every team. It requires careful namespace permissions, network policies, and resource limits. A dedicated cluster provides stronger separation, but costs more and takes more effort to operate.

### EKS instead of ECS

EKS provides Kubernetes features such as namespaces, RBAC, and a large ecosystem of deployment tools.

### GitOps deployments with Argo CD

GitHub Actions builds and health-checks the demo image, publishes it to ECR, and commits the image tags to the team deployment manifests in GitHub. Argo CD reads the changed manifests and applies them to EKS. This keeps the desired deployment state in version control and makes changes easier to review. The assessment workflow is manually triggered, and this adds another component that the platform team must operate.

### Shared RDS with logical separation

A shared RDS service can reduce cost and operational overhead compared with a database for every team. Each team must have separate database credentials and access limited to its own database. This is weaker isolation than dedicated database instances, so teams with stricter requirements can use dedicated databases.

### Shared monitoring with tenant labels

A shared OpenTelemetry and New Relic setup gives the platform team a common view of service health. Telemetry should include a team identifier so it can be filtered and reported by team. Access to monitoring data must be controlled where teams should not see one another's data.

## 7. Estimated monthly AWS cost

This is an estimate for a shared platform in eu-central-1. It assumes the services run continuously for a 730-hour month. Actual costs depend on workload, traffic, storage, and AWS pricing at deployment time.

| Service or resource | Calculation / assumption | Monthly cost |
|---|---|---:|
| Amazon EKS cluster | $0.10 × 730 hours | $73.00 |
| EKS worker nodes | 3 × m6i.large × $0.115 × 730 hours | $251.85 |
| Node storage (EBS) | 150 GB gp3 × $0.0952 | $14.28 |
| NAT gateways and processing | 3 gateways × $0.052 × 730 + 100 GB × $0.052 | $119.08 |
| Application Load Balancer | 730 hours + 1 average LCU | $25.55 |
| Amazon RDS | Multi-AZ db.t4g.medium + 100 GB provisioned storage (200 GB billed across primary and standby) | $131.81 |
| Amazon ECR and Amazon S3 | 30 GB ECR + 50 GB S3 | $6.15 |
| Data transfer and other usage | Provisional allowance | $10.00 |
| **Estimated AWS monthly total** | **Sum of listed services** | **$631.72** |

The EKS cluster line assumes standard version support at $0.10 per hour for 730 hours. Worker nodes, storage, networking, and other AWS resources are billed separately. New Relic is an external service and is not included in the AWS total. Its cost depends on the chosen plan and telemetry volume.
