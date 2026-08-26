locals {
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    },
    var.tags
  )
}

module "vpc" {
  source = "./modules/vpc"

  vpc_cidr             = var.vpc_cidr
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames
  name                 = var.project_name
  tags                 = local.common_tags
}

module "subnets" {
  source = "./modules/subnets"

  vpc_id               = module.vpc.vpc_id
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  name                 = var.project_name
  tags                 = local.common_tags
}

module "igw" {
  source = "./modules/igw"

  vpc_id = module.vpc.vpc_id
  name   = var.project_name
  tags   = local.common_tags
}

module "nat" {
  source = "./modules/nat"

  nat_gateway_count = var.nat_gateway_count
  public_subnet_ids = module.subnets.public_subnet_ids
  name              = var.project_name
  tags              = local.common_tags

  depends_on = [module.igw]
}

module "route_tables" {
  source = "./modules/route_tables"

  vpc_id             = module.vpc.vpc_id
  igw_id             = module.igw.igw_id
  nat_gateway_ids    = module.nat.nat_gateway_ids
  nat_gateway_count  = var.nat_gateway_count
  public_subnet_ids  = module.subnets.public_subnet_ids
  private_subnet_ids = module.subnets.private_subnet_ids
  availability_zones = var.availability_zones
  name               = var.project_name
  tags               = local.common_tags
}