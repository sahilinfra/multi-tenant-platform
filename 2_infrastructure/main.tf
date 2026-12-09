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