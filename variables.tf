variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project name for tagging"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, uat, prod)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where resources will be deployed"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the EC2 instance"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "sentinel_token" {
  description = "SentinelOne token for endpoint protection"
  type        = string
  sensitive   = true
}

variable "public_ip" {
  description = "Whether to assign a public IP to the EC2 instance"
  type        = bool
}

variable "iam_instance_profile" {
  description = "IAM instance profile name"
  type        = string
}

variable "instance_type" {
  description = "Instance type for EC2"
  type        = string
  default     =  "t3.large"
}

variable "graf_instance_type" {
  description = "Instance type for EC2"
  type        = string
  default     =  "t3.large"
}

variable "prom_instance_type" {
  description = "Instance type for EC2"
  type        = string
  default     = "t3.large"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
  default     = "darkey"
}

variable "owner" {
  description = "Tag for OWNER"
  type        = string
  default     = ""
}

variable "business" {
  description = "Tag for BUSINESS"
  type        = string
  default     = ""
}

variable "service" {
  description = "Tag for SERVICE"
  type        = string
  default     = ""
}

variable "cost_center" {
  description = "Tag for COST-CENTER"
  type        = string
  default     = ""
}

variable "ccoe_backup" {
  description = "Tag for CCOE-BACKUP"
  type        = string
  default     = ""
}

variable "budget" {
  description = "Tag for BUDGET"
  type        = string
  default     = ""
}

variable "monitoring_instance_name" {
  description = "Prometheus instance name for tagging"
  type        = string
}

variable "data_instance_name" {
  description = "Grafana instance name for tagging"
  type        = string
}