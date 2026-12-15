module "vpc" {
  source       = "./modules/vpc"
  vpc_cidr     = var.vpc_cidr
  project_name = var.project_name
}

module "nat_gateway" {
  source               = "./modules/NAT"
  vpc_cidr             = module.vpc.vpc_cidr_block
  vpc_id               = module.vpc.vpc_id
  project_name         = var.project_name
  public_subnet_cidrs  = [module.vpc.public_subnet_1a_cidr, module.vpc.public_subnet_2b_cidr]
  private_subnet_cidrs = [module.vpc.private_subnet_3a_cidr, module.vpc.private_subnet_4b_cidr, module.vpc.private_subnet_5a_cidr, module.vpc.private_subnet_6b_cidr]
  vpc_name             = "${var.project_name}-vpc"
  availability_zones   = data.aws_availability_zones.available.names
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
