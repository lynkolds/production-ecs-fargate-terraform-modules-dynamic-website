#environment variables

variable "region" {}
variable "named_profile" {}
variable "project_name" {}
variable "environment" {}

#vpc variables
variable "vpc_cidr" {}
variable "public_subnet_az1_cidr" {}
variable "public_subnet_az2_cidr" {}
variable "private_app_subnet_az1_cidr" {}
variable "private_app_subnet_az2_cidr" {}
variable "private_data_subnet_az1_cidr" {}
variable "private_data_subnet_az2_cidr" {}

#rds variables

variable "database_snapshot_identifier" {}
variable "database_instance_class" {}
variable "database_instance_identifier" {}
variable "multi_az_deployment" {}
variable "database_deletion_protection" {
  description = "Controls RDS deletion protection from the deployment repo."
  type        = bool
  default     = true
}


#acm variables
variable "certificate_arn" {}

#alb variables
variable "target_type" {}

#ecr variables
variable "repo_name" {}
variable "image_tag_mutability" {}
variable "force_delete" {}
variable "scan_on_push" {}
variable "enable_lifecycle_policy" {}
variable "lifecycle_keep_last_n" {}
variable "tags" {}

#secret manager variables
variable "secret_json" {}

#ecs non secret env

#variable "app_name" {}
#variable "app_url" {}
#variable "db_host" {}
#variable "db_port" {}
#variable "db_name" {}
#variable "db_username" {}

#ecs task definition and service

#variable "cpu_architecture" {}
#variable "container_name" {}
#variable "container_image" {}
#variable "ecs_desired_count" {}

#asg variables
#variable "sns_email" {}
#variable "ecs_service_min_capacity" {}
#variable "ecs_service_max_capacity" {}


#record set variables
#variable "record_name" {}
#variable "domain_name" {}
