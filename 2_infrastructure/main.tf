module "network" {
  source = "./modules/network"

  project_name = var.project_name
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
}

module "eks" {
  source = "./modules/eks"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  team_role_arns     = var.team_role_arns
}

module "ecr" {
  source   = "./modules/ecr"
  for_each = var.team_names

  repository_name = "${var.project_name}/${var.environment}/${each.key}/app"
}

module "github_actions_oidc" {
  source = "./modules/github_actions_oidc"

  repository_owner = "sahilinfra"
  repository_name  = "multi-tenant-platform"
  branch_name      = "main"

  ecr_repository_arns = {
    for team_name, repository in module.ecr :
    team_name => repository.repository_arn
  }
}

module "artifacts" {
  source = "./modules/s3"

  project_name = var.project_name
  environment  = var.environment
}

module "database" {
  source = "./modules/rds"

  project_name               = var.project_name
  environment                = var.environment
  vpc_id                     = module.network.vpc_id
  private_subnet_ids         = module.network.private_subnet_ids
  eks_node_security_group_id = module.eks.node_security_group_id
  database_name              = var.database_name
  master_username            = var.database_master_username
  instance_class             = var.database_instance_class
  allocated_storage_gb       = var.database_allocated_storage_gb
  multi_az                   = var.database_multi_az
  backup_retention_days      = var.database_backup_retention_days
}

module "tenant_workload_access" {
  source   = "./modules/tenant_workload_access"
  for_each = var.team_names

  project_name        = var.project_name
  environment         = var.environment
  team_name           = each.key
  cluster_name        = module.eks.cluster_name
  aws_region          = var.aws_region
  artifact_bucket_arn = module.artifacts.bucket_arn
}