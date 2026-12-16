# Add EC2 instance
resource "aws_instance" "main" {
  ami             = var.ami_id
  instance_type   = var.instance_type
  security_groups = [module.vpc.security_group_id]
  subnet_id       = module.vpc.public_subnet_1a_id

  tags = {
    Name = var.instance_name
  }
}

