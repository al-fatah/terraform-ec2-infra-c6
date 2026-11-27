
# Create EC2 instance
resource "aws_instance" "public" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnet.public.id
  associate_public_ip_address = true
  key_name                    = data.aws_key_pair.selected.key_name
  vpc_security_group_ids      = [aws_security_group.allow_ssh.id]

  tags = {
    Name      = var.instance_name
    Project   = "terraform-ec2-lab"
    ManagedBy = "Terraform"
  }
}

# Create security group
resource "aws_security_group" "allow_ssh" {
  name        = var.security_group_name
  description = "Allow SSH inbound"
  vpc_id      = data.aws_vpc.selected.id

  tags = {
    Name      = var.security_group_name
    ManagedBy = "Terraform"
  }
}

# Allow inbound SSH traffic
resource "aws_vpc_security_group_ingress_rule" "allow_ssh_ipv4" {
  security_group_id = aws_security_group.allow_ssh.id
  description       = "Allow SSH from trusted IP"
  cidr_ipv4         = var.ssh_cidr
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}
