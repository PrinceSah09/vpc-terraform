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

key_name  = "vpc-lab-key"
ssh_allowed_cidr_blocks = ["223.185.33.203/32"]
