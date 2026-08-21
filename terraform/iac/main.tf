#storing these as local variables for easy access and reference
locals {
  region = var.region
  project_name = var.project_name
  environment = var.environment
}

#create vpc module,   source = ssh url of the terraform module  github repo plus//vpc...the vpc folder in the repo
module "vpc" {
    source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//vpc"
    region = local.region
    project_name = local.project_name
    environment = local.environment
    vpc_cidr = var.vpc_cidr
    public_subnet_az1_cidr = var.public_subnet_az1_cidr 
    public_subnet_az2_cidr = var.public_subnet_az2_cidr
    private_app_subnet_az1_cidr = var.private_app_subnet_az1_cidr
    private_app_subnet_az2_cidr = var.private_app_subnet_az2_cidr
    private_data_subnet_az1_cidr = var.private_data_subnet_az1_cidr
    private_data_subnet_az2_cidr = var.private_data_subnet_az2_cidr
    }
    
    #create natgateways...ource = ssh url of the terraform module  github repo plus//natgateway...the natgateway folder in the repo
    module "nat_gateway"{
    source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//natgateway"
    project_name = local.project_name
    environment = local.environment
    public_subnet_az1_id = module.vpc.public_subnet_az1_id
    public_subnet_az2_id = module.vpc.public_subnet_az2_id
    internet_gateway = module.vpc.internet_gateway
    vpc_id = module.vpc.vpc_id
    private_app_subnet_az1_id = module.vpc.private_app_subnet_az1_id
    private_data_subnet_az1_id = module.vpc.private_data_subnet_az1_id
    private_app_subnet_az2_id = module.vpc.private_app_subnet_az2_id
    private_data_subnet_az2_id = module.vpc.private_data_subnet_az2_id
    }

    #create security groups..source = ssh url of the terraform module  github repo plus//security-groups...the security-groups folder in the repo
    module "security_group" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//security-group"
      project_name = local.project_name
      environment = local.environment
      vpc_id = module.vpc.vpc_id
    }

    #launch rds instance...source = ssh url of the terraform module  github repo plus//rds...rds folder in the repo
    module "rds" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//rds"
      project_name = local.project_name
      environment = local.environment
      private_data_subnet_az1_id = module.vpc.private_data_subnet_az1_id
      private_data_subnet_az2_id = module.vpc.private_data_subnet_az2_id
      database_snapshot_identifier = var.database_snapshot_identifier
      database_instance_class = var.database_instance_class
      database_instance_identifier = var.database_instance_identifier
      multi_az_deployment = var.multi_az_deployment
      database_security_group_id = module.security_group.database_security_group_id

      database_deletion_protection = var.database_deletion_protection
    }

    #create Application load balancer..alb folder
    module "application_load_balancer" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//alb"
      project_name = local.project_name
      environment = local.environment
      alb_security_group_id = module.security_group.alb_security_group_id
      public_subnet_az1_id = module.vpc.public_subnet_az1_id
      public_subnet_az2_id = module.vpc.public_subnet_az2_id
      target_type = var.target_type
      vpc_id = module.vpc.vpc_id
      certificate_arn = var.certificate_arn
    }
  module "ecr" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//ecr"

      project_name = var.project_name
      environment  = var.environment
      repo_name    = var.repo_name

      image_tag_mutability     = var.image_tag_mutability
      scan_on_push             = var.scan_on_push
      force_delete             = var.force_delete
      enable_lifecycle_policy  = var.enable_lifecycle_policy
      lifecycle_keep_last_n    = var.lifecycle_keep_last_n

      tags = var.tags
    }


    #create secrets in AWS Secrets Manager
    module "secrets_manager" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//secrets-manager"
      project_name = local.project_name
      secret_json  = var.secret_json
    }

    #create ecs task execution role
    module "ecs_task_execution_role" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//ecs-task-execution-role"
       project_name = local.project_name
       environment = local.environment
       secret_arn = module.secrets_manager.secret_arn
      }
