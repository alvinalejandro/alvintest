# General Settings
project_name         = "<project-name>"                 # e.g., my-app, analytics-platform"
environment          = "prod"                           # e.g., prod"
region               = "<aws-region>"                   # e.g., eu-west-1, us-east-1"

# Network Settings
subnet_id            = "<subnet-id>"                    # e.g., subnet-xxxxxxxx"
vpc_id               = "<vpc-id>"                       # e.g., vpc-xxxxxxxx"

# EC2 Instance Settings
ami_id               = "<ami-id>"                       # e.g., ami-xxxxxxxx"
instance_type        = "<instance-type>"                # e.g., t3.micro, t3.small"
key_name             = "<ec2-keypair-name>"             # must already exist in AWS"
iam_instance_profile = "<iam-instance-profile-name>"    # e.g., AmazonSSMManagedInstanceCore"
public_ip            = <true-or-false>                  # true = assign public IP, false = private only

# Prometheus and Grafana Instance Settings
graf_instance_type   = "<grafana-instance-type>"        # e.g., t3.large"
prom_instance_type   = "<prometheus-instance-type>"     # e.g., t3.large"

# Tags and Metadata
owner                = "<owner-or-team>"                # e.g., team-project@organization.com
business             = "<business-unit>"                # e.g., Finance, Marketing
service              = "<service-name>"                 # e.g., billing-api
cost_center          = "<cost-center-code>"             # e.g., ABC12345
ccoe_backup          = "<backup-policy>"                # e.g., DAILY, WEEKLY
budget               = "<budget-tag>"                

# Instance Naming Conventions
monitoring_instance_name = "<prometheus-instance-name>" # e.g., prometheus"
data_instance_name       = "<grafana-instance-name>"    # e.g., grafana"