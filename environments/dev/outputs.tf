output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_instance_id" {
  value = module.ec2_public.instance_id
}

output "public_instance_ip" {
  value = module.ec2_public.public_ip
}

output "private_instance_id" {
  value = module.ec2_private.instance_id
}

output "private_instance_ip" {
  value = module.ec2_private.private_ip
}

output "ssh_public" {
  value = "ssh -i ~/.ssh/${var.key_name}.pem ubuntu@${module.ec2_public.public_ip}"
}

output "ssh_private" {
  value = "ssh -i ~/.ssh/${var.key_name}.pem -J ubuntu@${module.ec2_public.public_ip} ubuntu@${module.ec2_private.private_ip}"
}
