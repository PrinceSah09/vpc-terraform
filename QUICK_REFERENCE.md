# Quick Reference

## Check AWS Resources (Billing Audit)

```bash
# Default (dev profile, ap-south-1 region)
./check-aws-resources.sh

# Custom profile
./check-aws-resources.sh prod

# Custom profile and region
./check-aws-resources.sh prod us-east-1
```

---

## Deploy

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

## View Outputs

```bash
terraform output
terraform output vpc_id
terraform output public_instance_ip
terraform output private_instance_ip
terraform output ssh_public
terraform output ssh_private
```

## SSH Connections

### Public Instance
```bash
ssh -i ~/.ssh/your-key.pem ubuntu@PUBLIC_IP
```

### Private Instance (via jump)
```bash
ssh -i ~/.ssh/your-key.pem -J ubuntu@PUBLIC_IP ubuntu@PRIVATE_IP
```

### With agent forwarding
```bash
ssh -i ~/.ssh/your-key.pem -A ubuntu@PUBLIC_IP
ssh ubuntu@PRIVATE_IP
```

### Copy files
```bash
# To public
scp -i ~/.ssh/key.pem file.txt ubuntu@PUBLIC_IP:/home/ubuntu/

# To private
scp -i ~/.ssh/key.pem -o ProxyJump=ubuntu@PUBLIC_IP file.txt ubuntu@PRIVATE_IP:/home/ubuntu/
```

## Common Commands

```bash
terraform plan              # Preview changes
terraform apply             # Apply changes
terraform destroy           # Delete all resources
terraform output            # Show outputs
terraform state list        # List resources
terraform validate          # Validate syntax
terraform fmt -recursive .  # Format code
```

## Configuration

### Change instance type
```hcl
# In terraform.tfvars
public_instance_type = "t3.small"
```

### Change region
```hcl
# In terraform.tfvars
aws_region = "us-east-1"
availability_zones = ["us-east-1a", "us-east-1b"]
```

### Add your IP for SSH
```hcl
# In terraform.tfvars
ssh_allowed_cidr_blocks = ["1.2.3.4/32"]
```

### Get your IP
```bash
curl ifconfig.me
```

## AWS CLI Commands

### List instances
```bash
aws ec2 describe-instances --output table
```

### List key pairs
```bash
aws ec2 describe-key-pairs
```

### List VPCs
```bash
aws ec2 describe-vpcs --output table
```

### Stop instances
```bash
aws ec2 stop-instances --instance-ids i-xxxxx
```

### Start instances
```bash
aws ec2 start-instances --instance-ids i-xxxxx
```

## Troubleshooting

### Can't SSH
```bash
# Check security group
terraform output

# Add your IP
ssh_allowed_cidr_blocks = ["YOUR_IP/32"]
terraform apply
```

### Wrong AWS credentials
```bash
# Check profiles
cat ~/.aws/credentials | grep '^\['

# Update terraform.tfvars
aws_profile = "dev"
```

### Terraform errors
```bash
terraform validate
terraform fmt -recursive .
terraform init -upgrade
```

## Deploy UAT

```bash
cd environments/uat
vim terraform.tfvars  # Update values
terraform init
terraform apply
```

## Destroy Everything

```bash
terraform plan -destroy
terraform destroy
```

## File Structure

```
├── modules/
│   ├── vpc/main.tf
│   ├── vpc/variables.tf
│   ├── vpc/outputs.tf
│   ├── ec2/main.tf
│   ├── ec2/variables.tf
│   └── ec2/outputs.tf
└── environments/
    ├── dev/
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── terraform.tfvars  # Edit this
    │   ├── outputs.tf
    │   ├── providers.tf
    │   └── backend.tf
    └── uat/
```

## What to Edit

**Before first deploy:** `environments/dev/terraform.tfvars`
- `key_name` - Your EC2 key pair name
- `ssh_allowed_cidr_blocks` - Your IP address

**For customization:** `environments/dev/terraform.tfvars`
- `instance_type` - Change instance size
- `root_volume_size` - Change disk size
- `vpc_cidr` - Change network range

## Useful Snippets

### View instance details
```bash
terraform state show module.ec2_public.aws_instance.this
```

### Check AWS profile
```bash
echo $AWS_PROFILE
export AWS_PROFILE=dev
```

### Refresh state
```bash
terraform refresh
```

### View plan without applying
```bash
terraform plan -out=plan.tfplan
terraform show plan.tfplan
```
