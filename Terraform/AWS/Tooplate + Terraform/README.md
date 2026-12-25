Below is a production-structured Terraform configuration for AWS that provisions:

1. A **VPC + 2 public subnets** across Availability Zones (required by ALB).
2. **Layered Security Groups**: ALB accepts port 80 from `0.0.0.0/0`; EC2 instances accept port 80 **only** from the ALB security group (and optional SSH from your IP).
3. An **EC2 Launch Template** on Ubuntu with `user_data` installing Apache2 and deploying a Tooplate HTML archive (with a safe fallback page if the external zip URL is blocked or changed).
4. **2 EC2 instances** launched from that Launch Template (`count = 2`), attached to an **`aws_lb_target_group`** via `aws_lb_target_group_attachment`.
5. An **Application Load Balancer (ALB)** listening on port 80 and forwarding to the target group.

---

### Project Layout

```text
terraform-tooplate-alb/
├── providers.tf
├── variables.tf
├── network.tf
├── security.tf
├── compute.tf
├── alb.tf
├── outputs.tf
└── scripts/
    └── userdata.sh

```

### 1. `providers.tf`

```hcl
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

```

### 2. `variables.tf`

```hcl
variable "aws_region" {
  type        = string
  default     = "ap-south-1"
  description = "AWS region for deployment"
}

variable "project_name" {
  type        = string
  default     = "tooplate-web"
  description = "Prefix used for resource names and tags"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "instance_type" {
  type        = string
  default     = "t3.micro"
}

variable "instance_count" {
  type        = number
  default     = 2
}

variable "key_name" {
  type        = string
  default     = null
  description = "Optional EC2 key pair name for SSH access"
}

variable "admin_ssh_cidr" {
  type        = string
  default     = null
  description = "Your /32 IP CIDR for SSH (leave null to disable port 22)"
}

variable "tooplate_zip_url" {
  type        = string
  default     = "https://www.tooplate.com/zip-templates/2135_mini_finance.zip"
  description = "Direct zip URL for the Tooplate template"
}

```

### 3. `network.tf`

```hcl
data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-${count.index + 1}"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

```

### 4. `security.tf`

```hcl
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Allow HTTP port 80 from internet to ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-ec2-sg"
  description = "Allow HTTP port 80 only from ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  dynamic "ingress" {
    for_each = var.admin_ssh_cidr != null ? [var.admin_ssh_cidr] : []
    content {
      description = "SSH from admin IP"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    description = "All outbound for apt and template fetch"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}

```

### 5. `scripts/userdata.sh`

```bash
#!/bin/bash
set -euo pipefail
exec > >(tee /var/log/tooplate-bootstrap.log | logger -t tooplate-bootstrap -s) 2>&1

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y apache2 unzip curl

systemctl enable --now apache2

TMP_DIR="/tmp/tooplate"
rm -rf "$TMP_DIR"
mkdir -p "$TMP_DIR"

ZIP_URL="${tooplate_zip_url}"
if curl -fsSL --retry 3 --max-time 30 "$ZIP_URL" -o "$TMP_DIR/template.zip"; then
  unzip -qo "$TMP_DIR/template.zip" -d "$TMP_DIR/extracted"
  SRC_DIR="$(find "$TMP_DIR/extracted" -maxdepth 2 -name 'index.html' -printf '%h\n' | head -n1)"
  if [ -n "$SRC_DIR" ]; then
    rm -rf /var/www/html/*
    cp -r "$SRC_DIR"/* /var/www/html/
  fi
fi

# Fallback index.html so ALB health checks pass even if external zip fails
if [ ! -f /var/www/html/index.html ]; then
  INSTANCE_ID="$(curl -s http://169.254.169.254/latest/meta-data/instance-id || hostname)"
  cat <<EOF > /var/www/html/index.html
<!doctype html>
<html>
  <head><title>Apache2 Ready</title></head>
  <body><h1>Serving from ${INSTANCE_ID}</h1></body>
</html>
EOF
fi

chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html
systemctl restart apache2

```

### 6. `compute.tf`

```hcl
data "aws_ami" "ubuntu_2404" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_launch_template" "web" {
  name_prefix            = "${var.project_name}-lt-"
  image_id               = data.aws_ami.ubuntu_2404.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  update_default_version = true

  vpc_security_group_ids = [aws_security_group.ec2.id]

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 enforced
    http_put_response_hop_limit = 1
  }

  user_data = base64encode(templatefile("${path.module}/scripts/userdata.sh", {
    tooplate_zip_url = var.tooplate_zip_url
  }))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-node"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_instance" "web" {
  count = var.instance_count

  subnet_id = aws_subnet.public[count.index % length(aws_subnet.public)].id

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  tags = {
    Name = format("%s-web-%02d", var.project_name, count.index + 1)
  }
}

```

### 7. `alb.tf`

```hcl
resource "aws_lb" "web" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id

  tags = {
    Name = "${var.project_name}-alb"
  }
}

resource "aws_lb_target_group" "web" {
  name     = "${var.project_name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    enabled             = true
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.project_name}-tg"
  }
}

resource "aws_lb_target_group_attachment" "web" {
  count = var.instance_count

  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.web[count.index].id
  port             = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

```

### 8. `outputs.tf`

```hcl
output "alb_dns_name" {
  value       = aws_lb.web.dns_name
  description = "Access the Tooplate site at http://<alb_dns_name>"
}

output "instance_ids" {
  value = aws_instance.web[*].id
}

output "launch_template_id" {
  value = aws_launch_template.web.id
}

```

### Deploy & Verify

```bash
terraform init
terraform validate
terraform apply -auto-approve
curl -I "http://$(terraform output -raw alb_dns_name)"

```

### Production Notes

* **Direct EC2 `count` vs. Auto Scaling Group:** Using `aws_instance` with `aws_lb_target_group_attachment` matches your request to explicitly manage 2 instances from the launch template, though production fleets normally wrap the launch template in an `aws_autoscaling_group` for automatic replacement.
* **Template artifact integrity:** In production, host the Tooplate zip in a versioned S3 bucket (with an IAM instance profile instead of public outbound `curl`) and verify its SHA-256 checksum.
* **TLS / Remote state:** Add an ACM certificate + HTTPS `:443` listener on the ALB, and move Terraform state to an S3 backend with DynamoDB/S3 locking.
