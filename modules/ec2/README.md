# EC2 Module

Creates EC2 instances with security groups.

## Usage

```hcl
module "ec2" {
  source = "../../modules/ec2"

  name_prefix         = "dev-web-server"
  vpc_id              = module.vpc.vpc_id
  subnet_id           = module.vpc.public_subnet_ids[0]
  instance_type       = "t3.micro"
  key_name            = "my-key-pair"
  associate_public_ip = true

  ingress_rules = [
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "HTTP"
    }
  ]

  allow_ssh       = true
  ssh_cidr_blocks = ["1.2.3.4/32"]

  tags = {
    Environment = "dev"
  }
}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| name_prefix | string | - | Name prefix |
| vpc_id | string | - | VPC ID |
| subnet_id | string | - | Subnet ID |
| instance_type | string | t3.micro | Instance type |
| key_name | string | "" | SSH key pair |
| associate_public_ip | bool | false | Associate public IP |
| allow_ssh | bool | true | Allow SSH |
| ssh_cidr_blocks | list(string) | [] | SSH CIDR blocks |
| ingress_rules | list(object) | [] | Ingress rules |
| root_volume_size | number | 20 | Root volume size (GB) |
| tags | map(string) | {} | Tags |

## Outputs

| Name | Description |
|------|-------------|
| instance_ids | Instance IDs |
| instance_private_ips | Private IPs |
| instance_public_ips | Public IPs |
| security_group_id | Security group ID |
