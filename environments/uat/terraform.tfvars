project_name = "myproject"
aws_region   = "ap-south-1"
aws_profile  = "dev"

vpc_cidr             = "10.1.0.0/16"
public_subnet_cidrs  = ["10.1.1.0/24"]
private_subnet_cidrs = ["10.1.11.0/24"]
availability_zones   = ["ap-south-1a"]

public_instance_type    = "t3.small"
public_root_volume_size = 20

private_instance_type    = "t3.small"
private_root_volume_size = 30

key_name                = "vpc-lab-key"
ssh_allowed_cidr_blocks = []
