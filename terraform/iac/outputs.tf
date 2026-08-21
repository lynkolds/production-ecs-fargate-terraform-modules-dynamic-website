#secrets manager outputs
output "secret_arn" {
  value = module.secrets_manager.secret_arn
}

output "secret_name" {
  value = module.secrets_manager.secret_name
}

#ecr outputs
output "repository_name" {
  value = module.ecr.repository_name
}

output "repository_arn" {
  value = module.ecr.repository_arn
}

output "repository_url" {
  # Use this for docker tag/push
  value = module.ecr.repository_url
}
