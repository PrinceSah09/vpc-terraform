locals {
  common_tags = {
    Environment = "uat"
    ManagedBy   = "Terraform"
    Project     = var.project_name
  }
}

module "vpc" {
  source = "../../modules/vpc"

  environment          = "uat"
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones

  tags = local.common_tags
}

module "ec2_public" {
  source = "../../modules/ec2"

  name_prefix         = "uat-public"
  vpc_id              = module.vpc.vpc_id
  subnet_id           = module.vpc.public_subnet_ids[0]
  instance_type       = var.public_instance_type
  key_name            = var.key_name
  associate_public_ip = true
  root_volume_size    = var.public_root_volume_size
  ssh_cidr_blocks     = var.ssh_allowed_cidr_blocks

  tags = local.common_tags
}

module "ec2_private" {
  source = "../../modules/ec2"

  name_prefix         = "uat-private"
  vpc_id              = module.vpc.vpc_id
  subnet_id           = module.vpc.private_subnet_ids[0]
  instance_type       = var.private_instance_type
  key_name            = var.key_name
  associate_public_ip = false
  root_volume_size    = var.private_root_volume_size
  ssh_cidr_blocks     = [module.vpc.vpc_cidr]

  tags = local.common_tags
}
