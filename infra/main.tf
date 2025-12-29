module "vpc" {
  source = "./modules/vpc"

  name                   = var.name
  vpc_cidr               = var.vpc_cidr
  public_subnet_cidrs    = var.public_subnet_cidrs
  enable_private_subnets = var.enable_private_subnets
  private_subnet_cidrs   = var.private_subnet_cidrs
  enable_nat_gateway     = var.enable_nat_gateway
  tags                   = var.tags
}

module "prefect_ec2" {
  source = "./modules/prefect_ec2"

  name            = var.name
  vpc_id          = module.vpc.vpc_id
  public_subnet_id = module.vpc.public_subnet_ids[0]

  instance_type     = var.instance_type
  root_volume_gb    = var.root_volume_gb
  expose_prefect_ui = var.expose_prefect_ui
  admin_cidr        = var.admin_cidr
  prefect_port      = var.prefect_port
  prefect_api_url   = var.prefect_api_url
  work_pool_name    = var.work_pool_name
  work_pool_concurrency = var.work_pool_concurrency
  user_data_replace_on_change = var.user_data_replace_on_change

  tags = var.tags
}
