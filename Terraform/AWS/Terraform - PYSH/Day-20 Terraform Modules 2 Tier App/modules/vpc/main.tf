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
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.app_vpc.id

  tags = {
    Name = "main"
  }
}

# Instead of Hardcoding lets fetch the AZs from AWS using Data Source
data "aws_availability_zones" "available" {
  state = "available"
}


# Create Public Subnet 1a
resource "aws_subnet" "public_subnet_1a" {
  vpc_id                  = aws_vpc.app_vpc.id
  cidr_block              = var.public_subnet_1a_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet-1a"
  }
}

# Create Public Subnet 2b
resource "aws_subnet" "public_subnet_2b" {
  vpc_id                  = aws_vpc.app_vpc.id
  cidr_block              = var.public_subnet_2b_cidr
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet-2b"
  }
}

# Create Route Table for Public Subnets
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.app_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
}

#create Route Table Association for Public Subnet 1a
resource "aws_route_table_association" "public_rt_assoc_1a" {
  subnet_id      = aws_subnet.public_subnet_1a.id
  route_table_id = aws_route_table.public_rt.id
}


# create Route Table Association for Public Subnet 2b
resource "aws_route_table_association" "public_rt_assoc_2b" {
  subnet_id      = aws_subnet.public_subnet_2b.id
  route_table_id = aws_route_table.public_rt.id
}


# Create Private Subnet 1a
resource "aws_subnet" "private_subnet_1" {
  vpc_id            = aws_vpc.app_vpc.id
  cidr_block        = var.private_subnet_3a_cidr
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "${var.project_name}-private-subnet-1a"
  }
}

# Create Private Subnet 4b
resource "aws_subnet" "private_subnet_2" {
  vpc_id            = aws_vpc.app_vpc.id
  cidr_block        = var.private_subnet_4b_cidr
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "${var.project_name}-private-subnet-4b"
  }
}

# Create Private Subnet 5a
resource "aws_subnet" "private_subnet_3" {
  vpc_id            = aws_vpc.app_vpc.id
  cidr_block        = var.private_subnet_5a_cidr
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "${var.project_name}-private-subnet-5a"
  }
}

# Create Private Subnet 6b
resource "aws_subnet" "private_subnet_4" {
  vpc_id            = aws_vpc.app_vpc.id
  cidr_block        = var.private_subnet_6b_cidr
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "${var.project_name}-private-subnet-6b"
  }
}
# Create NAT Gateway for Private Subnets
resource "aws_eip" "nat_eip" {
  domain = true

  # Ensure the Internet Gateway exists before allocating the EIP
  depends_on = [aws_internet_gateway.igw]
}

# Create NAT Gateway
resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet_1a.id

  tags = {
    Name = "${var.project_name}-nat-gateway"
  }
  # AWS recommends an explicit dependency on the Internet Gateway
  depends_on = [aws_internet_gateway.igw]
}


# Create Route Table for Private Subnets
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.app_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw.id
  }
}

# Create Route Table Association for Private Subnet 1a
resource "aws_route_table_association" "private_rt_assoc_1a" {
  subnet_id      = aws_subnet.private_subnet_1.id
  route_table_id = aws_route_table.private_rt.id
}

# Create Route Table Association for Private Subnet 4b
resource "aws_route_table_association" "private_rt_assoc_4b" {
  subnet_id      = aws_subnet.private_subnet_2.id
  route_table_id = aws_route_table.private_rt.id
}

# Create Route Table Association for Private Subnet 5a
resource "aws_route_table_association" "private_rt_assoc_5a" {
  subnet_id      = aws_subnet.private_subnet_3.id
  route_table_id = aws_route_table.private_rt.id
}

# Create Route Table Association for Private Subnet 6b
resource "aws_route_table_association" "private_rt_assoc_6b" {
  subnet_id      = aws_subnet.private_subnet_4.id
  route_table_id = aws_route_table.private_rt.id
}

# 
