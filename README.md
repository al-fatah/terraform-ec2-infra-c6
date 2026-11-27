# Terraform AWS EC2 Infrastructure – Coaching 6

![Terraform](https://img.shields.io/badge/Terraform-Infrastructure%20as%20Code-844FBA?logo=terraform)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonwebservices)
![Linux](https://img.shields.io/badge/Amazon%20Linux-2023-FCC624?logo=linux)
![Status](https://img.shields.io/badge/Status-Deployment%20Successful-success)

## Project Overview

This project demonstrates how to provision an Amazon EC2
instance and security group using Terraform on AWS.

The initial implementation used hardcoded AWS resource IDs.
The configuration was subsequently improved using Terraform
data sources, input variables and outputs to make the
infrastructure more reusable and maintainable.

This project was completed as part of Coaching 6 – Terraform
EC2 Infrastructure.

## Learning Objectives

- Understand Infrastructure as Code (IaC).
- Configure the Terraform AWS provider.
- Provision an Amazon EC2 instance.
- Create and configure an AWS security group.
- Retrieve existing AWS infrastructure using data sources.
- Eliminate hardcoded AWS resource IDs.
- Implement input variables and output values.
- Understand Terraform resource dependencies.
- Troubleshoot AWS IAM and networking issues.
- Manage infrastructure using the Terraform lifecycle.
- Practise secure infrastructure configuration.

## Technologies Used

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| Amazon Web Services | Cloud infrastructure |
| Amazon EC2 | Virtual compute instance |
| Amazon VPC | Virtual networking |
| Amazon Linux 2023 | EC2 operating system |
| AWS CLI | AWS resource management |
| Git | Version control |
| GitHub | Source code repository |
| Visual Studio Code | Development environment |
| SSH | Remote server access |

## Infrastructure Architecture

```mermaid
flowchart TD
    User["Local Machine / SSH Client"]
    TF["Terraform"]
    AWS["AWS Provider"]

    User --> TF
    TF --> AWS

    subgraph Discovery["Terraform Data Sources"]
        VPCData["Existing Default VPC"]
        SubnetData["Selected Subnet"]
        SubnetsData["All Subnets"]
        AMI["Amazon Linux 2023 AMI"]
        Key["Existing EC2 Key Pair"]
    end

    AWS --> Discovery

    VPCData --> SubnetData
    VPCData --> SubnetsData

    subgraph VPC["AWS VPC - 172.31.0.0/16"]
        subgraph Subnet["Selected Subnet - 172.31.32.0/20"]
            EC2["EC2 Instance"]
        end

        SG["Security Group - TCP 22"]
        SG --> EC2

        S2["Subnet - 172.31.0.0/20"]
        S3["Subnet - 172.31.16.0/20"]
    end

    VPCData --> SG
    SubnetData --> EC2
    AMI --> EC2
    Key --> EC2

    User -. "SSH via public IP" .-> EC2
```

## Infrastructure Configuration

| Component | Configuration |
|---|---|
| AWS Region | ap-southeast-1 (Singapore) |
| Availability Zone | ap-southeast-1a |
| VPC | Existing default VPC |
| VPC CIDR | 172.31.0.0/16 |
| Selected Subnet CIDR | 172.31.32.0/20 |
| Discovered Subnets | 3 |
| Instance Type | t2.micro |
| Operating System | Amazon Linux 2023 |
| Architecture | x86_64 |
| Public IPv4 | Enabled |
| Security Group | alfatah-sg |
| EC2 Instance Name | alfatah-ec2 |
| SSH Port | TCP 22 |
| SSH Access | Trusted IPv4 address (/32) |

## Project Structure

```text
terraform-ec2-infra-c6/
├── .gitignore
├── .terraform.lock.hcl
├── README.md
├── provider.tf
├── main.tf
├── data.tf
├── variables.tf
├── outputs.tf
└── terraform.tfvars.example
```

The local terraform.tfvars file is excluded from version
control.

## Terraform Configuration Files

| File | Description |
|---|---|
| provider.tf | Terraform and AWS provider configuration |
| main.tf | EC2, security group and SSH ingress resources |
| data.tf | Dynamic AWS infrastructure discovery |
| variables.tf | Input variable definitions |
| outputs.tf | Infrastructure output values |
| terraform.tfvars.example | Example input configuration |
| terraform.tfvars | Local input values, excluded from Git |
| .terraform.lock.hcl | Provider dependency lock file |
| .gitignore | Files excluded from version control |

## Terraform Resources

The following resources are created and managed by Terraform:

| Resource | Purpose |
|---|---|
| aws_instance.public | Creates the EC2 instance |
| aws_security_group.allow_ssh | Creates the security group |
| aws_vpc_security_group_ingress_rule.allow_ssh_ipv4 | Allows inbound SSH traffic |

## Terraform Data Sources

Data sources retrieve information about existing AWS resources
without creating or managing their lifecycle.

| Data Source | Purpose |
|---|---|
| aws_vpc.selected | Retrieves the existing default VPC |
| aws_subnet.public | Retrieves a subnet using its CIDR block |
| aws_subnets.all | Retrieves all subnet IDs within the VPC |
| aws_ami.amazon_linux | Retrieves the latest matching Amazon Linux 2023 AMI |
| aws_key_pair.selected | Retrieves an existing EC2 key pair |

### 1. Retrieve the Default VPC

```hcl
data "aws_vpc" "selected" {
  default = true
}
```

Reference the retrieved VPC ID:

```hcl
data.aws_vpc.selected.id
```

### 2. Retrieve a Specific Subnet

The subnet is dynamically retrieved using its CIDR block
within the selected VPC.

```hcl
data "aws_subnet" "public" {
  vpc_id     = data.aws_vpc.selected.id
  cidr_block = var.subnet_cidr
}
```

This ensures the selected subnet and security group belong
to the same VPC.

### 3. Retrieve All Subnets

```hcl
data "aws_subnets" "all" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
}
```

Reference the collection of subnet IDs:

```hcl
data.aws_subnets.all.ids
```

### 4. Retrieve the Latest Amazon Linux AMI

```hcl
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
```

Dynamic AMI discovery eliminates the need to manually
retrieve and update AMI IDs.

A newly released AMI may cause Terraform to propose replacing
an existing EC2 instance during a future plan.

### 5. Retrieve an Existing Key Pair

```hcl
data "aws_key_pair" "selected" {
  key_name = var.key_name
}
```

The key pair must already exist in the selected AWS region.

## Hardcoded vs Dynamic Configuration

| Configuration | Previous Approach | Improved Approach |
|---|---|---|
| VPC ID | Hardcoded | aws_vpc data source |
| Subnet ID | Hardcoded | aws_subnet data source |
| Subnet list | Manual discovery | aws_subnets data source |
| AMI ID | Hardcoded | aws_ami data source |
| Key pair | Hardcoded name | Variable and data source |
| AWS region | Hardcoded | Input variable |
| Instance type | Hardcoded | Input variable |
| SSH CIDR | Hardcoded | Input variable |
| Resource names | Hardcoded | Input variables |

## Prerequisites

Before deploying this project, ensure the following:

- An active AWS account.
- Terraform installed.
- AWS CLI installed and configured.
- Git installed.
- Appropriate AWS IAM permissions.
- An existing default VPC.
- An existing subnet with internet gateway routing.
- An existing EC2 key pair in the selected region.
- Access to the corresponding SSH private key.

Verify the required tools:

```bash
terraform --version
aws --version
git --version
```

Verify AWS authentication:

```bash
aws sts get-caller-identity
```

## Deployment Instructions

### Step 1: Clone the Repository

```bash
git clone <repository-url>
cd terraform-ec2-infra-c6
```

### Step 2: Configure Input Variables

Create a local variable configuration file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Update terraform.tfvars with the appropriate values:

```hcl
aws_region          = "ap-southeast-1"
subnet_cidr         = "172.31.32.0/20"
instance_type       = "t2.micro"
key_name            = "your-key-pair"
instance_name       = "alfatah-ec2"
security_group_name = "alfatah-sg"
ssh_cidr            = "YOUR_PUBLIC_IP/32"
```

Retrieve your current public IPv4 address:

```bash
curl -4 https://checkip.amazonaws.com
```

Replace YOUR_PUBLIC_IP with the returned IPv4 address.

### Step 3: Initialise Terraform

```bash
terraform init
```

Initialises the working directory and downloads the required
provider plugins.

### Step 4: Format the Configuration

```bash
terraform fmt
```

Formats Terraform configuration files consistently.

### Step 5: Validate the Configuration

```bash
terraform validate
```

Checks the syntax and internal consistency of the
configuration.

### Step 6: Generate an Execution Plan

```bash
terraform plan
```

Terraform retrieves the existing AWS infrastructure through
data sources and displays the proposed resource changes.

For a fresh deployment:

```text
Plan: 3 to add, 0 to change, 0 to destroy.
```

### Step 7: Deploy the Infrastructure

```bash
terraform apply
```

Review the execution plan and enter:

```text
yes
```

## Deployment Results

The infrastructure was successfully deployed.

```text
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.
```

| Resource | Status |
|---|---|
| VPC discovery | Successful |
| Subnet discovery | Successful |
| Multiple subnet discovery | Successful |
| AMI discovery | Successful |
| Key pair discovery | Successful |
| Security group creation | Successful |
| SSH ingress rule creation | Successful |
| EC2 instance creation | Successful |

## Terraform Outputs

The following output values are available after deployment:

| Output | Description |
|---|---|
| vpc_id | Retrieved VPC ID |
| vpc_cidr | VPC CIDR block |
| public_subnet_id | Selected subnet ID |
| all_subnet_ids | All subnet IDs within the VPC |
| availability_zone | Selected Availability Zone |
| ami_id | Retrieved Amazon Linux AMI ID |
| ami_name | Retrieved AMI name |
| security_group_id | Created security group ID |
| ec2_instance_id | Created EC2 instance ID |
| ec2_public_ip | EC2 public IPv4 address |
| ec2_private_ip | EC2 private IPv4 address |
| ec2_public_dns | EC2 public DNS hostname |

Display all outputs:

```bash
terraform output
```

Retrieve individual outputs:

```bash
terraform output -raw ec2_public_ip
terraform output vpc_id
terraform output all_subnet_ids
terraform output ami_name
```

## Connect to the EC2 Instance

Ensure the private key has the correct permissions:

```bash
chmod 400 ~/.ssh/your-key-pair.pem
```

Connect dynamically using the Terraform output:

```bash
ssh -i ~/.ssh/your-key-pair.pem \
  ec2-user@$(terraform output -raw ec2_public_ip)
```

Verify the instance after connecting:

```bash
whoami
hostname
cat /etc/os-release
uname -r
uname -m
ip addr
df -h
free -h
uptime
```

Exit the SSH session:

```bash
exit
```

## Terraform Console

Terraform Console can be used to explore data source
attributes, variables and expressions.

```bash
terraform console
```

Example expressions:

```hcl
data.aws_vpc.selected.id

data.aws_vpc.selected.cidr_block

data.aws_subnet.public.id

data.aws_subnets.all.ids

length(data.aws_subnets.all.ids)

data.aws_ami.amazon_linux.name

data.aws_key_pair.selected.key_name
```

Verify VPC consistency:

```hcl
data.aws_subnet.public.vpc_id == aws_security_group.allow_ssh.vpc_id
```

Expected result:

```text
true
```

Exit the console:

```text
exit
```

## Troubleshooting and Lessons Learned

### Issue 1: AWS IAM Permission Denied

Error:

```text
UnauthorizedOperation:
ec2:CreateSecurityGroup
```

Cause:

The IAM user did not have sufficient permissions to create
an EC2 security group.

Resolution:

Granted the appropriate EC2 permissions before retrying
the deployment.

Lesson:

Successful AWS authentication does not automatically grant
authorisation to perform AWS operations.

### Issue 2: Security Group and Subnet VPC Mismatch

Error:

```text
InvalidParameter:
Security group and subnet belong to different networks.
```

Cause:

The security group and selected subnet belonged to
different VPCs.

Resolution:

Referenced the same dynamically retrieved VPC when
selecting the subnet and creating the security group.

Lesson:

An EC2 instance must use a compatible security group
within its VPC.

### Issue 3: No Matching EC2 VPC Found

Error:

```text
Error: no matching EC2 VPC found
```

Cause:

The original data source searched for a custom VPC Name
tag that did not match the intended VPC.

Resolution:

Retrieved the existing default VPC dynamically.

```hcl
data "aws_vpc" "selected" {
  default = true
}
```

### Issue 4: No Matching EC2 Key Pair Found

Error:

```text
Error: no matching EC2 Key Pair found
```

Cause:

The key pair lookup did not match an existing key pair
in the configured AWS environment.

Resolution:

Used the correct existing key pair name in the local
Terraform configuration.

### Issue 5: No Matching EC2 Subnet Found

Error:

```text
Error: no matching EC2 Subnet found
```

Cause:

The existing subnets did not have Name tags, but the
Terraform data source was filtering by Name.

Resolution:

Replaced the Name tag filter with a CIDR-based lookup.

```hcl
data "aws_subnet" "public" {
  vpc_id     = data.aws_vpc.selected.id
  cidr_block = var.subnet_cidr
}
```

Lesson:

Data source filters must match the actual attributes
of existing infrastructure.

## Infrastructure Security

The following security practices are incorporated:

- SSH access restricted to a trusted IPv4 address.
- No unrestricted SSH access from 0.0.0.0/0.
- AWS credentials excluded from source control.
- SSH private keys excluded from source control.
- Terraform state files excluded from source control.
- Local variable values excluded from source control.
- Provider dependency lock file retained.
- AWS resource IDs dynamically retrieved.
- IAM least-privilege access recommended.

The security group permits inbound SSH traffic.
Additional outbound rules are required if the instance
needs to initiate internet connections.

## Terraform Lifecycle

```mermaid
flowchart LR
    A[terraform init] --> B[terraform fmt]
    B --> C[terraform validate]
    C --> D[terraform plan]
    D --> E[terraform apply]
    E --> F[Verify Infrastructure]
    F --> G[terraform destroy]
```

## Verify Infrastructure Consistency

Run:

```bash
terraform plan
```

If the configuration and infrastructure remain unchanged,
the expected result is:

```text
No changes. Your infrastructure matches the configuration.
```

This demonstrates Terraform idempotency.

## Clean Up Resources

To avoid unnecessary AWS charges, destroy the managed
resources when the lab is complete.

Preview the destruction plan:

```bash
terraform plan -destroy
```

Destroy the infrastructure:

```bash
terraform destroy
```

Review the plan and enter:

```text
yes
```

Expected result:

```text
Destroy complete! Resources: 3 destroyed.
```

### Resource Ownership

| Resource | Managed by Terraform | Destroyed |
|---|---|---|
| EC2 instance | Yes | Yes |
| Security group | Yes | Yes |
| SSH ingress rule | Yes | Yes |
| Existing VPC | No | No |
| Existing subnets | No | No |
| Existing key pair | No | No |
| Amazon Linux AMI | No | No |

Resources referenced through data sources are not managed
or destroyed by this Terraform configuration.

## Key Takeaways

- Terraform data sources retrieve existing infrastructure.
- Resource blocks manage infrastructure lifecycle.
- Input variables improve configuration reusability.
- Outputs expose useful infrastructure information.
- Dynamic discovery eliminates hardcoded resource IDs.
- VPC and subnet consistency is essential.
- IAM permissions control access to AWS operations.
- Terraform state tracks managed infrastructure.
- Terraform plans should be reviewed before applying changes.
- Infrastructure should be destroyed after completing a lab.

## Future Enhancements

- Provision a custom VPC using Terraform.
- Create public and private subnets.
- Configure an Internet Gateway.
- Create route tables and subnet associations.
- Introduce Terraform locals and conditional expressions.
- Deploy multiple EC2 instances using for_each.
- Implement reusable Terraform modules.
- Configure an Amazon S3 remote backend.
- Implement Terraform state locking.
- Integrate Terraform with GitHub Actions.
- Implement automated infrastructure security scanning.

## References

- [Terraform Documentation](https://developer.hashicorp.com/terraform/docs)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS VPC Data Source](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc)
- [AWS Subnet Data Source](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/subnet)
- [AWS Subnets Data Source](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/subnets)
- [AWS AMI Data Source](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ami)
- [AWS Key Pair Data Source](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/key_pair)
- [Amazon EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [Amazon VPC Documentation](https://docs.aws.amazon.com/vpc/)

## Author

Alfatah

DevOps | Cloud Computing | Infrastructure as Code

This repository documents my hands-on learning journey
in Terraform, AWS and DevOps engineering.