data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 3)
  cluster_tag        = "kubernetes.io/cluster/${var.project_name}-${var.environment}"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = "${var.project_name}-${var.environment}"
  cidr = var.vpc_cidr

  azs = local.availability_zones

  public_subnets = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24",
  ]

  private_subnets = [
    "10.0.16.0/20",
    "10.0.32.0/20",
    "10.0.48.0/20",
  ]

  enable_nat_gateway     = true
  one_nat_gateway_per_az = true

  enable_dns_support   = true
  enable_dns_hostnames = true

  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
    (local.cluster_tag)      = "shared"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
    (local.cluster_tag)               = "shared"
  }
}