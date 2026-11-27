# Retrieve the default VPC
data "aws_vpc" "selected" {
  default = true
}

# Retrieve a specific subnet using CIDR
data "aws_subnet" "public" {
  vpc_id     = data.aws_vpc.selected.id
  cidr_block = var.subnet_cidr
}

# Retrieve all subnets within the VPC
data "aws_subnets" "all" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
}

# Retrieve the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# Retrieve existing EC2 key pair
data "aws_key_pair" "selected" {
  key_name = var.key_name
}
