
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-southeast-1"
}

variable "subnet_cidr" {
  description = "CIDR block of the selected subnet"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Name of the existing EC2 key pair"
  type        = string
}

variable "instance_name" {
  description = "Name of the EC2 instance"
  type        = string
  default     = "alfatah-ec2"
}

variable "security_group_name" {
  description = "Name of the EC2 security group"
  type        = string
  default     = "alfatah-sg"
}

variable "ssh_cidr" {
  description = "Permitted IPv4 CIDR for SSH access"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.ssh_cidr)) &&
      endswith(var.ssh_cidr, "/32")
    )
    error_message = "Provide a valid IPv4 address with a /32 suffix."
  }
}
