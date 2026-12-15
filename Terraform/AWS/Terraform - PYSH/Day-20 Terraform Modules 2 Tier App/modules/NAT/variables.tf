variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets"
  type        = list(string)
}

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}
variable "private_subnet_3a_cidr" {
  description = "CIDR block for private subnet 3a"
  type        = string
}

variable "private_subnet_4b_cidr" {
  description = "CIDR block for private subnet 4b"
  type        = string
}

variable "private_subnet_5a_cidr" {
  description = "CIDR block for private subnet 5a"
  type        = string
}

variable "private_subnet_6b_cidr" {
  description = "CIDR block for private subnet 6b"
  type        = string
}

