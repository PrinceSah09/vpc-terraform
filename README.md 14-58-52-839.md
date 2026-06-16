# Terraform AWS VPC with EC2

Simple Terraform setup: VPC with 2 EC2 instances (1 public, 1 private).

## Quick Start

```bash
# 1. Check AWS resources (avoid bills)
./check-aws-resources.sh

# 2. Configure
cd environments/dev
vim terraform.tfvars  # Update key_name and ssh_allowed_cidr_blocks

# 3. Deploy
terraform init
terraform plan
terraform apply

# 4. Destroy
terraform destroy
```

See **HOW_TO_USE.md** for detailed guide.

---

## Structure

```
├── modules/
│   ├── vpc/       # VPC, subnets, IGW, routes
│   └── ec2/       # EC2 instance & security group
└── environments/
    ├── dev/       # Development
    └── uat/       # UAT
```

## What Gets Created

- **VPC** (10.0.0.0/16)
- **1 Public Subnet** + **1 Private Subnet**
- **Internet Gateway** (public subnet internet access)
- **1 Public EC2** (direct SSH access)
- **1 Private EC2** (SSH via jump host)
- **Security Groups** (SSH rules)

**No NAT Gateway** - Private instance cannot reach internet

**Cost: ~$18/month**

## Quick Start

### 1. Prerequisites

```bash
# AWS CLI configured
aws configure

# EC2 key pair exists
aws ec2 describe-key-pairs
```

### 2. Configure

Edit `environments/dev/terraform.tfvars`:

```hcl
key_name                = "your-key-name"     # REQUIRED
ssh_allowed_cidr_blocks = ["1.2.3.4/32"]      # REQUIRED - Your IP
```

Get your IP:
```bash
curl ifconfig.me
```

### 3. Deploy

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

### 4. Connect

```bash
# Get connection commands
terraform output ssh_public
terraform output ssh_private

# Public instance
ssh -i ~/.ssh/your-key.pem ubuntu@PUBLIC_IP

# Private instance (via jump)
ssh -i ~/.ssh/your-key.pem -J ubuntu@PUBLIC_IP ubuntu@PRIVATE_IP
```

## Configuration

File: `environments/dev/terraform.tfvars`

```hcl
project_name = "myproject"
aws_region   = "ap-south-1"
aws_profile  = "dev"

vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24"]
private_subnet_cidrs = ["10.0.11.0/24"]
availability_zones   = ["ap-south-1a"]

public_instance_type    = "t3.micro"
public_root_volume_size = 20

private_instance_type    = "t3.micro"
private_root_volume_size = 20

key_name                = "vpc-lab-key"
ssh_allowed_cidr_blocks = ["223.185.33.203/32"]
```

## Architecture

```
Internet
   │
   ▼
[Internet Gateway]
   │
   ├─────────────────┬
   │                 │
[Public Subnet]      │
   │                 │
[Public EC2]         │
   │                 │
   │            [Private Subnet]
   │                 │
   └────────► [Private EC2]
   (Jump Host)   (No Internet)
```

## Common Commands

```bash
terraform init              # Initialize
terraform plan              # Preview
terraform apply             # Deploy
terraform output            # Show outputs
terraform destroy           # Delete all
```

## Cost

- 2x EC2 t3.micro: ~$15/month
- EBS storage (40GB): ~$3/month
- **Total: ~$18/month**

## Security

- Public EC2: SSH from your IP only
- Private EC2: SSH from VPC only
- Encrypted EBS volumes
- No unnecessary internet access

## Troubleshooting

**Can't SSH to public:**
```bash
# Add your IP
ssh_allowed_cidr_blocks = ["YOUR_IP/32"]
terraform apply
```

**Can't SSH to private:**
```bash
# Use jump host
ssh -i ~/.ssh/key.pem -J ubuntu@PUBLIC_IP ubuntu@PRIVATE_IP
```

**Wrong AWS profile:**
```bash
# Check profiles
cat ~/.aws/credentials | grep '^\['

# Update terraform.tfvars
aws_profile = "correct-name"
```

## Check AWS Resources

```bash
# Run comprehensive check
./check-aws-resources.sh

# With custom profile/region
./check-aws-resources.sh prod us-east-1
```

**Checks:**
- Running EC2 instances
- NAT Gateways (expensive!)
- Elastic IPs (cost if unattached)
- EBS Volumes, Load Balancers, RDS
- Current month cost

See `AWS_CHECK_COMMANDS.md` for individual commands.

## Format Code

```bash
terraform fmt -recursive .
```

## Quick Reference

See `QUICK_REFERENCE.md` for more commands.
