# EC2 - AmazonLinux - Terraform

This module provisions a single EC2 instance using the latest Amazon Linux AMI. It is designed to support multiple deployment environments (`dev`, `uat`, `prod`, etc.) and comes pre-configured with essential monitoring and security tools.

## Features

- Deploys a **Single EC2 instance** using **Terraform**
- Uses the **latest Amazon Linux** AMI
- Supports multiple environments via parameterization (`dev`, `uat`, `prod`, etc.)
- Pre-installed with:
  - **SentinelOne Agent** (for endpoint protection)
  - **ServiceNow Agent** (for ITSM integration)
  - **Grafana** (for dashboard visualization)
  - **Prometheus** (for monitoring and metrics collection)
- Integrated with **GitHub Actions** for CI/CD provisioning and updates

# REQUIRED SETUP ON REPOSITORY

## Request IAM Assume role for the CICD Github Actions.

1. Prepare IAM Role Request
- **Role Name**: `<your desired name>-Actions-Role` (or follow org naming convention).
2. Attach Required Policy
- Request BAU to attach the following IAM policy to the role:
```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "EC2FullLifecycle",
            "Effect": "Allow",
            "Action": [
                "ec2:Create*",
                "ec2:RunInstances",
                "ec2:TerminateInstances",
                "ec2:StartInstances",
                "ec2:StopInstances",
                "ec2:Update*",
                "ec2:Modify*",
                "ec2:Delete*",
                "ec2:Describe*",
                "ec2:Associate*",
                "ec2:Disassociate*",
                "ec2:Replace*",
                "ec2:Revoke*",
                "ec2:AuthorizeSecurityGroupIngress",
                "ec2:AuthorizeSecurityGroupEgress"
            ],
            "Resource": "*"
        },
        {
            "Sid": "IAMPassRoleForInstanceProfile",
            "Effect": "Allow",
            "Action": [
                "iam:PassRole",
                "iam:GetInstanceProfile",
                "iam:ListInstanceProfiles",
                "iam:ListRoles"
            ],
            "Resource": "*"
        },
        {
            "Sid": "StatefilePermissions",
            "Effect": "Allow",
            "Action": [
                "s3:ListAllMyBuckets",
                "s3:ListBucket",
                "s3:CreateBucket",
                "s3:PutObject",
                "s3:DeleteObject",
                "s3:ListTagsForResource",
                "s3:GetObject"
            ],
            "Resource": [
                "*"
            ]
        }
    ]
}
```

3. Submit to BAU Team
- Provide BAU with:
    - GitHub org name
    - Policy JSON (above)
    - Request BAU to create the IAM Role and enable OIDC trust with GitHub Actions.

4. Receive Role ARN from BAU
- Example:
    - arn:aws:iam::<account-id>:role/GitHubActions-CICD-Role
    - Store the IAM Role ARN in GitHub Secrets for use in workflows.

## Cloning BNR Terraform Modules to Your repository

### Via CLI/CMD
1. Clone the source branch locally
   - git clone --single-branch --branch {branch-name} https://github.com/{source-org}/{source-repo}.git
   - cd {source-repo}
2. Replace:
   - {branch-name} – with the specific branch you want (e.g. ec2-amznlinux)
   - {source-org} – with the source GitHub organization
   - {source-repo} – with the source repository name
3. Add the destination repo as a remote
   - git remote add target https://github.com/{target-org}/{target-repo}.git
4. Push the branch to the target repo
   - git push target {branch-name}
5. Rename the cloned branch to main
   - git push target {branch-name}:main
6. Change the default branch setting in GitHub
   - Go to your own repository on your GitHub.
   - Click Settings → Branches.
   - Under Default branch, click the edit icon.
   - Select main from the dropdown.
   - Click Update.

### Via Local - Github Desktop
1. Download the Source Repository ZIP
   - Go to the source repository on GitHub.
   - Click the Code button → Download ZIP.
   - Save it to your local machine.

2. Extract the ZIP
   - Right-click the downloaded ZIP → Extract All (Windows) or use your system’s unzip tool.
   - Open the extracted folder and make sure the .github folder is visible (enable “Show hidden files” if needed).

3. Open the Target Repository in GitHub Desktop
   - Launch GitHub Desktop.
   - In the top menu, select File → Clone Repository.
   - Choose your target repository from your account and clone it to your local machine.

4. Copy Files (Including .github) into Target Repo Folder
   - In GitHub Desktop, with your target repository open, click Repository → Show in Explorer (Windows) or Repository → Show in Finder (Mac).
   - This will open the local folder of your cloned target repository.
   - Copy all contents from the extracted source repository folder (including .github) into this folder.
   - Overwrite files if prompted.

5. Commit and Push
   - Go back to GitHub Desktop — you’ll see all the new and modified files listed.
   - Enter a commit message (e.g., “Import source repository with workflows”).
   - Click Commit to main (or your branch name).
   - Click Push origin to upload everything to GitHub.

## Setting up environment/<env>.tfvars
Disclaimer: This specific module only supports ec2 instance type "t3.large" and above.

1. Navigate to the environment-specific tfvars file
2. Edit parameters based on your environment
3. Save the changes by pushing this changes on your repository

## Required GitHub Secrets

| Secret Name             | Description                                      |
|-------------------------|--------------------------------------------------|
| `IAM_ROLE`              | The IAM role ARN to assume for AWS credentials. |
| `AWS_REGION`            | The AWS region for the deployment.              |
| `SENTINEL_TOKEN`        | Token used as a Terraform variable used in Setting up Sentinel One. Please coordinate with Chris McLarty to obtain the appropriate Sentinel token for your deployment. |

### Add GitHub Secrets

Go to your GitHub repository:

- Navigate to **Settings** > **Secrets and variables** > **Actions**
- Click **New repository secret**
- Add the following secrets:
  - `IAM_ROLE`
  - `AWS_REGION`
  - `SENTINEL_TOKEN`

## Setting Up Environment for Production
This workflow uses an environment input in the "deploy.yaml" file to control deployments. Selecting prod runs the job in the production environment with stricter rules, environment-specific configs, and secrets to ensure safe and consistent releases.

### Steps

1. Go to Repository → Settings → Environments

2. Click New Environment → Name it prod

3. Add environment protection rules: Click the check box for "Required reviewers" and add the reviewer of your choice.

4. Find and click "Save Protection Rules" to save the configurations
  
# How to Run the Workflow

1. Go to the **Actions** tab in your GitHub repository.

2. Select the **Terraform-Deploy** workflow.

4. Click **Run workflow**.

5. Select the **ec2-amznlinux** branch and choose your desired environment from the dropdown menu.

6. Click **Run** to start the workflow.

## Workflow Overview

**Workflow file:** `.github/workflows/terraform-deploy.yml`  
**Terraform version:** `1.11.2`  
**Trigger:** Manual via GitHub UI (`workflow_dispatch`)

### Inputs

| Name        | Description        | Required | Options             | Default |
|-------------|--------------------|----------|----------------------|---------|
| environment | Select environment | Yes      | `dev`, `uat`, `prod` | `dev`   |

## Deployment Workflow Summary

1. **Checkout Repository**  
   Clones the repository into the GitHub Actions runner.

2. **Set Up Terraform**  
   Installs Terraform version `1.11.2` using the `hashicorp/setup-terraform` action.

3. **Set IAM Role from Secrets**  
   Sets the IAM role using the `INFRASANDBOX_IAM_ROLE` secret.

4. **Configure AWS Credentials**  
   Uses the `aws-actions/configure-aws-credentials` action to assume the IAM role and configure AWS credentials.

5. **Terraform Init**  
   Initializes Terraform using a backend configuration file corresponding to the selected environment:
backends/backend-dev.conf
backends/backend-uat.conf
backends/backend-prod.conf

6. **Terraform Validate**  
Validates the Terraform configuration.

7. **Terraform Plan**  
Generates and outputs a Terraform execution plan using:
environment/dev.tfvars
environment/uat.tfvars
environment/prod.tfvars

8. **Terraform Apply**  
Applies the generated plan automatically.

## Adding a New Environment (e.g., `dev-1`)

To support a new environment, follow these steps:

1. **Update Workflow File**  
   Edit `.github/workflows/terraform-deploy.yml` to include the new environment in the list of `options`:
   ```yaml
   options:
     - dev
     - dev-1  # Add this
     - uat
     - prod

2. **Create Backend Config**
   Create a backend configuration file for the new environment under the backends/ directory. This file should define your remote backend settings (e.g., S3, DynamoDB, region, etc.).
   Example:
   backends/backend-dev-1.conf
   Sample content:
   bucket = "your-state-bucket"
   key = "dev-1/terraform.tfstate"
   region = "us-east-1"

3. **Create tfvars File**
   Add a variable file under the environment/ directory:
   environment/dev-1.tfvars

4. **Commit Changes**
   Commit and push the changes:
   git add .
   git commit -m "Add support for dev-1 environment"
   git push origin main

# How to Run the Workflow

1. Go to the **Actions** tab in your GitHub repository.

2. Select the **Terraform-Deploy** workflow.

4. Click **Run workflow**.

5. Select the **ec2-amznlinux** branch and choose your desired environment from the dropdown menu.

6. Click **Run** to start the workflow.
