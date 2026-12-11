resource "aws_vpc" "app_vpc" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}


# Create Internet Gateway & attach it to VPC
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.app_vpc.id

  tags = {
    Name = "main"
  }
}

# Instead of Hardcoding lets fetch the AZs from AWS using Data Source
data "aws_availability_zones" "available" {
  state = "available"
}
