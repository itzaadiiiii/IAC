variable "project_name" {
  description = "Project name"
}


variable "region" {}
variable "vpc_cidr" {}

variable "public_subnet_1a_cidr" {}
variable "public_subnet_2b_cidr" {}
variable "private_subnet_3a_cidr" {}
variable "private_subnet_4b_cidr" {}
variable "private_subnet_5a_cidr" {}
variable "private_subnet_6b_cidr" {}
variable "db_username" {}
variable "db_password" {}
variable "certificate_domain_name" {}
variable "additional_certificate_domain_name" {}


variable "allowed_cidr" {
  description = "CIDR block allowed to access the RDS instance"
  type        = string
}

variable "db_name" {
  description = "Name of the database"
  type        = string
}

variable "username" {
  description = "Username for the database"
  type        = string
}

variable "password" {
  description = "Password for the database"
  type        = string
  sensitive   = true
}
