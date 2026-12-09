module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = "${var.project_name}-${var.environment}"
  kubernetes_version = "1.36"

  vpc_id                   = var.vpc_id
  subnet_ids               = var.private_subnet_ids
  control_plane_subnet_ids = var.private_subnet_ids

  endpoint_public_access  = false
  endpoint_private_access = true

  enable_cluster_creator_admin_permissions = true

  addons = {
    coredns = {}

    eks-pod-identity-agent = {
      before_compute = true
    }

    kube-proxy = {}

    vpc-cni = {
      before_compute = true

      configuration_values = jsonencode({
        enableNetworkPolicy = "true"
      })
    }
  }
  
  eks_managed_node_groups = {
    general = {
      name           = "general"
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["m6i.large"]

      min_size     = 3
      max_size     = 6
      desired_size = 3
      disk_size    = 50

      subnet_ids = var.private_subnet_ids
    }
  }

  authentication_mode = "API_AND_CONFIG_MAP"

  access_entries = {
    for team_name, role_arn in var.team_role_arns :
    team_name => {
      principal_arn     = role_arn
      kubernetes_groups = ["${team_name}-engineers"]
      type              = "STANDARD"
    }
  }
}