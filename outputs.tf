
output "vpc_id" {
  description = "Retrieved VPC ID"
  value       = data.aws_vpc.selected.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = data.aws_vpc.selected.cidr_block
}

output "public_subnet_id" {
  description = "Retrieved public subnet ID"
  value       = data.aws_subnet.public.id
}

output "all_subnet_ids" {
  description = "All subnet IDs within the VPC"
  value       = data.aws_subnets.all.ids
}

output "availability_zone" {
  description = "Availability Zone of the selected subnet"
  value       = data.aws_subnet.public.availability_zone
}

output "ami_id" {
  description = "Retrieved Amazon Linux AMI ID"
  value       = data.aws_ami.amazon_linux.id
}

output "ami_name" {
  description = "Amazon Linux AMI name"
  value       = data.aws_ami.amazon_linux.name
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.allow_ssh.id
}

output "ec2_instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.public.id
}

output "ec2_public_ip" {
  description = "EC2 public IPv4 address"
  value       = aws_instance.public.public_ip
}

output "ec2_private_ip" {
  description = "EC2 private IPv4 address"
  value       = aws_instance.public.private_ip
}

output "ec2_public_dns" {
  description = "EC2 public DNS hostname"
  value       = aws_instance.public.public_dns
}
