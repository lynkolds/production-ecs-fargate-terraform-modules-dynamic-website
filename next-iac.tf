#create ecs cluster, task definition and service
    module "ecs" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//ecs"
      region = local.region
      project_name = local.project_name
      environment = local.environment
      secret_arn = module.secrets_manager.secret_arn
      app_url = var.app_url
      app_name = var.app_name
      db_host = var.db_host
      db_port = var.db_port
      db_name = var.db_name
      db_username = var.db_username
      ecs_task_execution_role_arn = module.ecs_task_execution_role.ecs_task_execution_role_arn
      cpu_architecture = var.cpu_architecture
      ecs_desired_count = var.ecs_desired_count
      container_name = var.container_name
      container_image = var.container_image
      private_app_subnet_az1_id = module.vpc.private_app_subnet_az1_id
      private_app_subnet_az2_id = module.vpc.private_app_subnet_az2_id
      app_server_security_group_id = module.security_group.app_server_security_group_id
      alb_target_group_arn = module.application_load_balancer.alb_target_group_arn 
    }
  #create asg
    module "ecs_asg" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//asg"
      project_name = local.project_name
      environment = local.environment
      sns_email = var.sns_email
      ecs_service = module.ecs.ecs_service
      ecs_service_min_capacity = var.ecs_service_min_capacity
      ecs_service_max_capacity = var.ecs_service_max_capacity
    }

    #create record set in route53
    module "route_53" {
      source = "git@github.com:lynkolds/terraform-modules-for-ecs-docker-aws-secrets-manager-env.git//route53"
      domain_name = var.domain_name
      record_name = var.record_name
      application_load_balancer_dns_name = module.application_load_balancer.application_load_balancer_dns_name
      application_load_balancer_zone_id = module.application_load_balancer.application_load_balancer_zone_id
    }

    #print website url
    output "website_url" {
      value = "https://${var.record_name}.${var.domain_name}"
    }