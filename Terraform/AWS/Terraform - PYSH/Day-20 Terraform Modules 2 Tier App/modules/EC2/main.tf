data "amazon_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}


# Add EC2 instance
resource "aws_instance" "main" {
  ami             = data.amazon_ami.ubuntu.id
  instance_type   = var.instance_type
  security_groups = [module.vpc.security_group_id]
  subnet_id       = module.vpc.public_subnet_1a_id
  ssh_key_name    = var.ssh_key_name

  tags = {
    Name = var.instance_name
  }
}

