terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.91.0"
    }
  }
  backend "s3" {}
}

module "ec2_instance" {
  source               = "./modules/ec2"
  vpc_id               = var.vpc_id
  subnet_id            = var.subnet_id
  ami_id               = var.ami_id
  sentinel_token       = var.sentinel_token
  public_ip            = var.public_ip
  iam_instance_profile = var.iam_instance_profile
  instance_type        = var.instance_type
  key_name             = var.key_name
  project_name         = var.project_name
  environment          = var.environment
  default_tags = {
    PROJECT     = var.project_name
    OWNER       = var.owner
    BUSINESS    = var.business
    SERVICE     = var.service
    COST-CENTER = var.cost_center
    CCOE-BACKUP = var.ccoe_backup
    BUDGET      = var.budget
    ENVIRONMENT = var.environment
  }
}

module "prometheus" {
  source                   = "./modules/prometheus"
  region                   = var.region
  vpc_id                   = var.vpc_id
  subnet_id                = var.subnet_id
  ami_id                   = var.ami_id
  sentinel_token           = var.sentinel_token
  public_ip                = var.public_ip
  iam_instance_profile     = var.iam_instance_profile
  prom_instance_type       = var.prom_instance_type
  key_name                 = var.key_name
  project_name             = var.project_name
  monitoring_instance_name = var.monitoring_instance_name
  environment              = var.environment
  default_tags = {
    PROJECT     = var.project_name
    OWNER       = var.owner
    BUSINESS    = var.business
    SERVICE     = var.service
    COST-CENTER = var.cost_center
    CCOE-BACKUP = var.ccoe_backup
    BUDGET      = var.budget
    ENVIRONMENT = var.environment
  }
  depends_on = [module.ec2_instance]
}

module "grafana" {
  source                   = "./modules/grafana"
  vpc_id                   = var.vpc_id
  subnet_id                = var.subnet_id
  ami_id                   = var.ami_id
  sentinel_token           = var.sentinel_token
  public_ip                = var.public_ip
  iam_instance_profile     = var.iam_instance_profile
  graf_instance_type       = var.graf_instance_type
  key_name                 = var.key_name
  project_name             = var.project_name
  data_instance_name       = var.data_instance_name
  environment              = var.environment
  default_tags = {
    PROJECT     = var.project_name
    OWNER       = var.owner
    BUSINESS    = var.business
    SERVICE     = var.service
    COST-CENTER = var.cost_center
    CCOE-BACKUP = var.ccoe_backup
    BUDGET      = var.budget
    ENVIRONMENT = var.environment
  }
}