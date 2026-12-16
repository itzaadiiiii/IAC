# Add EC2 instance
resource "aws_instance" "main" {
  ami             = var.ami_id
  instance_type   = var.instance_type
  security_groups = [var.security_group_id]
  subnet_id       = var.subnet_id

  tags = {
    Name = var.instance_name
  }
}

