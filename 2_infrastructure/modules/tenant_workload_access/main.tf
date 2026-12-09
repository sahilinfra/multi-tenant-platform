data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

locals {
  cluster_arn = "arn:${data.aws_partition.current.partition}:eks:${var.aws_region}:${data.aws_caller_identity.current.account_id}:cluster/${var.cluster_name}"
  secret_name = "${var.project_name}/${var.environment}/${var.team_name}/database"
}

resource "aws_secretsmanager_secret" "database_credentials" {
  name                    = local.secret_name
  description             = "Database connection details for ${var.team_name}; populate after the tenant database is bootstrapped."
  recovery_window_in_days = 7
}

resource "aws_iam_role" "workload" {
  name = "${var.project_name}-${var.environment}-${var.team_name}-workload"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "pods.eks.amazonaws.com"
      }
      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]
      Condition = {
        StringEquals = {
          "aws:RequestTag/eks-cluster-arn"            = local.cluster_arn
          "aws:RequestTag/kubernetes-namespace"       = var.team_name
          "aws:RequestTag/kubernetes-service-account" = var.service_account_name
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "workload_access" {
  name = "${var.team_name}-own-s3-prefix-and-db-secret"
  role = aws_iam_role.workload.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListOnlyOwnArtifactPrefix"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = var.artifact_bucket_arn
        Condition = {
          StringLike = {
            "s3:prefix" = [
              "${var.team_name}/",
              "${var.team_name}/*"
            ]
          }
        }
      },
      {
        Sid    = "ReadWriteOnlyOwnArtifacts"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:AbortMultipartUpload"
        ]
        Resource = "${var.artifact_bucket_arn}/${var.team_name}/*"
      },
      {
        Sid      = "ReadOnlyOwnDatabaseSecret"
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue"]
        Resource = aws_secretsmanager_secret.database_credentials.arn
      }
    ]
  })
}

resource "aws_eks_pod_identity_association" "workload" {
  cluster_name    = var.cluster_name
  namespace       = var.team_name
  service_account = var.service_account_name
  role_arn        = aws_iam_role.workload.arn

  depends_on = [aws_iam_role_policy.workload_access]
}
