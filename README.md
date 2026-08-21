# Production-Ready AWS Dockerized Dynamic Web App Deployment with Terraform Modules

<a id="architecture-diagram"></a>

![Architecture](images/architecture-image/tf-modules-ecs-dynamic-architecture-image.png)

## Project Overview

This project demonstrates a **production-style AWS deployment** of a containerized dynamic web application using Terraform Modules.

The architecture is fully automated and follows AWS best practices for scalability, security, and high availability.

## Table of Contents

1. [Architecture Diagram](#architecture-diagram)
2. [Project Overview](#project-overview)
3. [Services and Technologies](#services-and-technologies)
4. [Key Characteristics](#key-characteristics)
5. [Architecture Overview](#architecture-overview)
6. [Infrastructure Components](#infrastructure-components)
7. [Prerequisites](#prerequisites)
8. [Modules](#modules)
9. [Repository Structure](#repository-structure)
10. [Terraform State Management](#terraform-state-management)
11. [`terraform/iac/` Configuration Summary](#terraformiac-configuration-summary)
12. [Deployment Guide](#deployment-guide)
13. [Verification Checklist](#verification-checklist)
14. [Cleanup](#cleanup)
15. [Notes & Best Practices](#notes--best-practices)

## Services and Technologies

- Docker — Containerization
- Amazon ECR — Container image registry
- Amazon ECS Fargate — Serverless container orchestration
- Amazon RDS — Managed relational database
- AWS Secrets Manager — Secure configuration and secrets injection
- Amazon VPC — Networking foundation
- Application Load Balancer — Traffic routing and health checks
- Amazon CloudWatch — Logs, metrics, and monitoring
- Amazon SNS — Auto Scaling alert notifications
- Amazon Route 53 — DNS management
- AWS Certificate Manager — HTTPS/TLS certificates
- Terraform — Infrastructure as Code

## Key Characteristics

- Uses existing domain in Route 53
- Uses existing SSL certificate (ACM)
- Restores database from RDS snapshot
- Stores configuration securely in AWS Secrets Manager
- Enforces HTTPS (HTTP → HTTPS redirect)
- Application is live immediately after `terraform apply`

---

## Architecture Overview

### Request Flow
```text
Users
→ Route 53
→ Application Load Balancer
→ ECS Fargate Tasks
→ Amazon RDS
```

- HTTP requests are redirected to HTTPS
- ECS services run in private subnets
- Application traffic is distributed through the ALB
- RDS database is restored from a snapshot

### Runtime Behavior

- Containers pull images from ECR  
- `DB_PASSWORD` is injected from AWS Secrets Manager  
- Application connects to RDS using dynamic endpoint  

## Infrastructure Components
Terraform provisions:
* VPC (Multi-AZ)
* Public subnets (ALB, NAT)
* Private subnets (ECS)
* DB subnets (RDS)
* Internet Gateway + NAT Gateways
* Route tables
* Security groups
* Application Load Balancer
* ECS Cluster (Fargate)
* ECS Service + Task Definition
* RDS (from snapshot)
* Secrets Manager integration

## Prerequisites

- AWS Account
- Existing Route 53 domain
- Existing ACM certificate (validated)
- Existing RDS snapshot
- AWS CLI configured
- Docker installed
- Terraform installed
- Git configured

## Modules
All infrastructure components are defined as reusable Terraform modules hosted in a [separate GitHub repository](https://github.com/lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env):
```text
git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git
```

These modules abstract the creation of core AWS resources (VPC, ECS, RDS, ALB, Secrets Manager), allowing the deployment repository to orchestrate infrastructure in a modular and maintainable way.

## Repository Structure
```
project-root/
├── assets/rentzone/           # Dockerized application source and scripts
├── images/                    # Architecture diagram and screenshots
├── /terraform/bootstrap/      # Terraform state management infrastructure code
├── /terraform/iac/            # Main infrastructure code
└── .gitignore
└── next-iac.tf                # ECS and ASG Infrastructure code
└── README.md

```
---

## Terraform State Management
This project uses a remote backend:
- S3 bucket → stores Terraform state
- DynamoDB table → provides state locking

The S3 bucket and DynamoDB table must be created before running `terraform init` on the `terraform/iac/`folder for the project.

The `terraform/bootstrap/` directory contains the root Terraform configuration that consumes the reusable bootstrap module to provision the S3 backend and DynamoDB state locking resources.

- In the directory, provide values for the following variables in a `terraform.tfvars` file. 
```
# AWS Configuration (Bootstrap)

region = ""
  # AWS region where backend resources will be CREATED
  # Example: "us-east-1"

named_profile = ""
  # AWS CLI profile used to authenticate Terraform
  # Must already be configured locally (e.g., "default")


# Terraform State Infrastructure

s3_bucket_name_for_tf_state = ""
  # Name of the S3 bucket to be CREATED for storing Terraform state
  # Must be globally unique across all AWS accounts
  # Example: "my-terraform-state-bucket-12345"

dynamodb_table_name = ""
  # Name of the DynamoDB table to be CREATED for state locking

force_destroy = false
  # Controls whether Terraform can delete a non-empty S3 bucket
  
```
In an integrated terminal for `terraform/bootstrap/` , run:
```
terraform init
terraform plan
terraform apply
```

---

## `terraform/iac/` Configuration Summary
### Database Configuration

* RDS is restored from snapshot
* Snapshot must include:

  * Schema
  * Tables
  * Seed data (optional)

### Secrets Management

* The password of the RDS instance is stored as a secret in AWS Secrets Manager
* Injected into ECS at runtime

### Load Balancer Configuration

**Listeners**

* HTTP (80) → Redirect to HTTPS (301)
* HTTPS (443) → Forward to ECS

### Security Groups

**ALB**

* 80, 443 → Public

**ECS**

* 80 → ALB only

**RDS**

* DB port → ECS only


### IAM Roles

#### ECS Task Execution Role

Required for:

* Pulling images (ECR)
* Logging (CloudWatch)
* Retrieving secrets

Policies:

* `AmazonECSTaskExecutionRolePolicy`
* `secretsmanager:GetSecretValue`


### ECS Configuration

**Task Definition**

* Launch type: Fargate
* CPU: 256
* Memory: 512
* Port: 80
* Secrets injected
* Logging enabled

**Service**

* Attached to ALB
* Runs in private subnets
* Auto scaling enabled


### DNS Configuration

Route 53:

* Type: A Record (Alias)
* Name: `www`
* Target: ALB


### SSL Configuration

ACM Certificate:

* Covers `www.domainname`
* Must be validated
* Must be in same region as ALB

---

## Deployment Guide

## `terraform/iac/` Deployment Steps

### 1. Provide values for the following variables in a `terraform.tfvars` file. 
```
# ==========================================================
# VPC / NETWORKING VARIABLES
# ==========================================================
region = "us-east-1"
named_profile = ""
project_name =""
environment = "dev"
vpc_cidr = "10.0.0.0/16"
public_subnet_az1_cidr = "10.0.0.0/24" 
public_subnet_az2_cidr = "10.0.1.0/24"
private_app_subnet_az1_cidr = "10.0.2.0/24"
private_app_subnet_az2_cidr = "10.0.3.0/24"
private_data_subnet_az1_cidr = "10.0.4.0/24"
private_data_subnet_az2_cidr ="10.0.5.0/24"

# ==========================================================
# RDS VARIABLES
# ==========================================================
database_snapshot_identifier = "" # identifier of the RDS snapshot used to restore the database
database_instance_class = "" 
database_instance_identifier = "" # must match the original instance identifier from the snapshot for endpoint consistency
multi_az_deployment = "" # boolean. true  = high availability enabled, false = single AZ deployment
database_deletion_protection = true # only change to "false" if intention is to delete RDS instance.

# ==========================================================
# ACM VARIABLES
# ==========================================================
# Existing ACM certificate ARN used for HTTPS on the ALB
certificate_arn = ""

# ==========================================================
# APPLICATION LOAD BALANCER VARIABLES
# ==========================================================
target_type = "ip"

# ==========================================================
# ECR VARIABLES
# ==========================================================
# Name of the ECR repository to create
repo_name    = ""

image_tag_mutability    = "IMMUTABLE"
force_delete            = true
scan_on_push            = true
enable_lifecycle_policy = true
lifecycle_keep_last_n   = 30

tags = {
  Project = "" # project_name
}

# ==========================================================
# AWS SECRETS MANAGER VARIABLES
# ==========================================================
# Sensitive application secret stored in AWS Secrets Manager
secret_json = {
    DB_PASSWORD = ""
}
  
```
### 2. Provide values for the following variables in a `backend.tfvars` file. 
```
bucket = ""  # Name of the S3 bucket created in the `terraform/bootstrap/` step.
                 # This bucket stores your Terraform state file.

    key    = "dynamic-website/terraform.tfstate"
                 # Path to the state file INSIDE the bucket.
                 # Format: <folder>/<statefile>
                 # Terraform will automatically:
                 #   1. Create the folder (if it doesn't exist)
                 #   2. Store the state file inside it

    region  = ""  # AWS region where the S3 bucket and DynamoDB table exist
    profile = ""  # AWS CLI profile used for authentication (e.g., "default")

    dynamodb_table = ""  # Name of DynamoDB table created in `bootstrap/`
                        # Used for state locking to prevent concurrent changes
```

### 3. In an integrated terminal for `terraform/iac/` folder , run:
```
terraform init -backend-config backend.tfvars
terraform plan
terraform apply
```
After resource creation, terraform will output the value of `ecr_repository_uri` needed for next step.

![image](images/screenshots/terraform-iac-launch-screenshot.png)
---
### 4. Build Docker Image

The `assets/rentzone/` folder in this repository contains the Dockerfile, AppServiceProvider.php file, and application codes.
- Ensure Docker Engine is running on local machine.

#### Open `assets/rentzone/` in integrated terminal.

```
docker build -t imagename .
```
Verify:
```
docker image ls
```

Tag image
```
docker tag imagename <ecr-repo-uri>:v1
```
Sign into ECR
```
aws ecr get-login-password | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com
```
Push image
```
docker push <ecr-repo-uri>:v1
```
- In the ECR repository, note the uri of the image.

![TIP]
If Amazon ECR returns a `400 Bad Request` error during image push (manifest commit failure), rebuild and push the image using:

```bash
docker buildx build --platform linux/amd64 --provenance=false -t <ecr-repository-uri>:<tag> --push .
```
This commonly resolves OCI/provenance manifest compatibility issues between Docker BuildKit and Amazon ECR.

### 5. Add ECS, ECS-ASG AND ROUTE53 code to `terraform/iac/main.tf`.
- Append the code in `next-iac.tf` to `terraform/iac/main.tf`.
- Create variables for these and enter their values in the `terraform.tfvars` file.
```
# ==========================================================
# NON-SECRET APPLICATION ENVIRONMENT VARIABLES
# ==========================================================
app_name = ""    
app_url = ""
db_host = ""
db_port = ""
db_name = ""
db_username = ""

# ==========================================================
# ECS CLUSTER / TASK DEFINITION / SERVICE VARIABLES
# ==========================================================

cpu_architecture = "X86_64"
container_name = ""  # Name of the container to launch inside the ECS task definition
container_image = "" # URI of image from the ECR repository
ecs_desired_count = # Starting number of ECS Fargate tasks when the service is created

# ==========================================================
# ECS ASG
# ==========================================================
sns_email = "" # email address for SNS subscription
ecs_service_max_capacity = # Maximum number of ECS Fargate tasks autoscaling can run
ecs_service_min_capacity = # Minimum number of ECS Fargate tasks autoscaling keeps running
# ==========================================================
# ROUTE 53 VARIABLES
# ==========================================================
# Existing Route 53 hosted zone domain name
domain_name = "" # domainname

record_name = "www" # DNS record name to create
```

In an integrated terminal for `terraform/iac/` folder , run:
```
terraform init -backend-config backend.tfvars
terraform plan
terraform apply
```
![image](images/screenshots/terraform-after-ecs-and-asg-launch-screenshot.png)
---
![image](images/screenshots/terraform-ecs-shows-tasks-running-screenshot.png)
---
![image](images/screenshots/cloudwatch-alarm-screenshot.png)
---
Validate Deployment
* https://your-domain-name 

![image](images/screenshots/dynamic-website-only-lynkolds-screenshot.png)

* https://www.your-domain-name

![image](images/screenshots/dynamic-website-comprehensive-screenshot.png)


---
## Verification Checklist

* Target group health checks pass
* Application connects to DB
* Secrets injected correctly
* Security groups properly restricted

## Cleanup 
* Disable RDS instance deletion protection by setting `database_deletion_protection` to `false` in the terraform/iac/terraform.tfvars file.
* In the integrated terminal for the terraform/iac/ folder, run `terraform apply` to apply the change.
* Then run `terraform destroy`.
* For the bootstrap stack, set `force_destroy = true` to allow Terraform to delete the non-empty S3 bucket.

## Notes & Best Practices

* Never commit .tfstate files or any .tfvars files containing sensitive values.
* Always use remote backend (S3 + DynamoDB)
* Keep ECS Fargate tasks in private subnets
* Restrict RDS access to ECS only
* Use Secrets Manager for sensitive data
* Enforce HTTPS via ALB redirect