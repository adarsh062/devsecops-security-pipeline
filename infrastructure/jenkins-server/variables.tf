# ============================================================
# Variables — Jenkins & SonarQube Server
# Customize these values in a terraform.tfvars file or via
# environment variables (TF_VAR_*) before running apply.
# ============================================================

variable "aws_region" {
  description = "AWS region where all resources will be deployed"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project identifier used for naming and tagging all resources"
  type        = string
  default     = "enterprise-devsecops"
}

variable "environment" {
  description = "Deployment environment (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "ami_id" {
  description = "Ubuntu 22.04 LTS AMI ID. This value is region-specific — check the AWS console for the correct AMI in your region."
  type        = string
  default     = "ami-0f5ee92e2d63afc18" # Ubuntu 22.04 LTS — ap-south-1
}

variable "instance_type" {
  description = "EC2 instance type for the Jenkins + SonarQube server. t2.large minimum for SonarQube."
  type        = string
  default     = "t2.large"
}

variable "key_name" {
  description = "Name of the existing AWS EC2 key pair used for SSH access"
  type        = string
  default     = "EC2-key"
}

variable "volume_size" {
  description = "Root EBS volume size in GB for the Jenkins server"
  type        = number
  default     = 30
}

variable "vpc_cidr" {
  description = "CIDR block for the project VPC"
  type        = string
  default     = "10.123.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.123.1.0/24"
}

variable "availability_zone" {
  description = "Availability zone for the public subnet"
  type        = string
  default     = "ap-south-1a"
}
