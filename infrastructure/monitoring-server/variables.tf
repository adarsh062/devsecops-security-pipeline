# ============================================================
# Variables — Monitoring Server (Prometheus + Grafana)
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
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "ami_id" {
  description = "Ubuntu 22.04 LTS AMI ID. Region-specific — check AWS console for your region."
  type        = string
  default     = "ami-0f5ee92e2d63afc18" # Ubuntu 22.04 LTS — ap-south-1
}

variable "instance_type" {
  description = "EC2 instance type for the monitoring server. t2.medium is sufficient for Prometheus + Grafana."
  type        = string
  default     = "t2.medium"
}

variable "key_name" {
  description = "Name of the existing AWS EC2 key pair used for SSH access"
  type        = string
  default     = "EC2-key"
}

variable "volume_size" {
  description = "Root EBS volume size in GB for the monitoring server"
  type        = number
  default     = 20
}
