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
  type    = string
  default = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "instance_count" {
  type    = number
  default = 2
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
  default     = "https://www.tooplate.com/zip-templates/2166_ivory_flow.zip"
  description = "Direct zip URL for the Tooplate template"
}
