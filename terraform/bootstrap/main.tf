terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.region
  profile = var.named_profile
}

module "bootstrap" {
  source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//bootstrap"

  s3_bucket_name_for_tf_state = var.s3_bucket_name_for_tf_state
  dynamodb_table_name         = var.dynamodb_table_name
  force_destroy = var.force_destroy
  
}