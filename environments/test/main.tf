module "network" {
  source = "../../modules/network"

  name_prefix         = local.name_prefix
  vpc_cidr            = var.vpc_cidr
  azs                 = var.azs
  public_subnet_cidrs = var.public_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  db_subnet_cidrs     = var.db_subnet_cidrs
}

module "security" {
  source = "../../modules/security"

  name_prefix = local.name_prefix
  vpc_id      = module.network.vpc_id
}

module "load_balancer" {
  source = "../../modules/load-balancer"

  name_prefix       = local.name_prefix
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id

  # Le health check vérifie le backend, pas seulement la page statique
  health_check_path = "/api/health"
}

module "compute" {
  source = "../../modules/compute"

  name_prefix           = local.name_prefix
  app_subnet_ids        = module.network.app_subnet_ids
  app_sg_id             = module.security.app_sg_id
  target_group_arn      = module.load_balancer.target_group_arn
  instance_profile_name = module.security.instance_profile_name
  instance_type         = var.instance_type
  min_size              = var.min_size
  max_size              = var.max_size
  desired_capacity      = var.desired_capacity
  tags                  = local.common_tags

  # Application 3 tiers : frontend + backend, connectés à la base RDS
  aws_region        = var.aws_region
  app_frontend      = file("${path.root}/../../app/frontend/index.html")
  app_backend       = file("${path.root}/../../app/backend/app.py")
  db_host           = module.database.db_endpoint
  db_name           = module.database.db_name
  db_user           = module.database.db_username
  db_password_param = module.database.db_password_param
}

module "database" {
  source = "../../modules/database"

  name_prefix       = local.name_prefix
  db_subnet_ids     = module.network.db_subnet_ids
  db_sg_id          = module.security.db_sg_id
  db_instance_class = var.db_instance_class
  multi_az          = var.db_multi_az
}

module "storage" {
  source = "../../modules/storage"

  name_prefix = local.name_prefix
  aws_region  = var.aws_region
  tags        = local.common_tags
}
