variable "project_name" {
  description = "Project name"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "aws_profile" {
  description = "AWS CLI profile"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)
}

variable "public_instance_type" {
  description = "Public instance type"
  type        = string
}

variable "public_root_volume_size" {
  description = "Public root volume size (GB)"
  type        = number
}

variable "private_instance_type" {
  description = "Private instance type"
  type        = string
}

variable "private_root_volume_size" {
  description = "Private root volume size (GB)"
  type        = number
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
}

variable "ssh_allowed_cidr_blocks" {
  description = "CIDR blocks for SSH"
  type        = list(string)
}
