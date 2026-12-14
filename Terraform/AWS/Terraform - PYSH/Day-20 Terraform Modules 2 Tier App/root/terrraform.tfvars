project_name           = "two-tier-app"
region                 = "ap-south-1"
vpc_cidr               = "10.0.0.0/16"
public_subnet_1a_cidr  = "10.0.1.0/24"
public_subnet_2b_cidr  = "10.0.2.0/24"
private_subnet_3a_cidr = "10.0.3.0/24"
private_subnet_4b_cidr = "10.0.4.0/24"
private_subnet_5a_cidr = "10.0.5.0/24"
private_subnet_6b_cidr = "10.0.6.0/24"
# Variable that we pass for RDS Module
db_username                        = "admin"
db_password                        = "aditya@123"
certificate_domain_name            = "aadiitya.xyz"
additional_certificate_domain_name = "www.aadiitya.xyz"


allowed_cidr      = "0.0.0.0/0"
db_name           = "mydatabase"
username          = "admin"
password          = "aditya@123"
engine            = "mysql"
engine_version    = "8.0"
instance_class    = "db.t3.micro"
allocated_storage = 20
