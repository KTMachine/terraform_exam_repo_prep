# Root module: no resources of its own. It wires four child modules together.
# Values flow in through module arguments (child variables) and out through module outputs.

locals {
  use_https = var.domain_name != ""
}

module "network" {
  source = "./modules/network"

  name               = var.lab
  region             = var.region
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  enable_nat_gateway = var.enable_nat_gateway
}

module "security" {
  source = "./modules/security"

  name                    = var.lab
  vpc_id                  = module.network.vpc_id
  enable_https            = local.use_https
  enable_instance_connect = var.enable_instance_connect
  eice_subnet_id          = module.network.first_private_subnet_id
}

module "alb" {
  source = "./modules/alb"

  name              = var.lab
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
  domain_name       = var.domain_name
  subdomain         = var.subdomain
}

module "app" {
  source = "./modules/app"

  name               = var.lab
  instance_type      = var.instance_type
  app_version        = var.app_version
  app_sg_id          = module.security.app_sg_id
  private_subnet_ids = values(module.network.private_subnet_ids)
  target_group_arn   = module.alb.target_group_arn
  asg_min            = var.asg_min
  asg_desired        = var.asg_desired
  asg_max            = var.asg_max
  cpu_target         = var.cpu_target

  # User data runs dnf, which needs the S3 endpoint. Nothing the app module reads
  # references the endpoint, so the dependency has to be stated.
  depends_on = [module.network]
}
