module "vpc" {
  source       = "./modules/vpc"
  vpc_cidr     = var.vpc_cidr
  project_name = var.project_name
}

module "rds" {
  source               = "../modules/RDS"
  subnet_ids           = module.vpc.private_subnet_ids
  vpc_id               = module.vpc.vpc_id
  allowed_cidr         = var.allowed_cidr
  private_subnet_ids   = module.vpc.private_subnet_ids
  db_name              = var.db_name
  username             = var.username
  password             = var.password
  engine               = var.engine
  engine_version       = var.engine_version
  instance_class       = var.instance_class
  allocated_storage    = var.allocated_storage
  parameter_group_name = var.parameter_group_name
}
