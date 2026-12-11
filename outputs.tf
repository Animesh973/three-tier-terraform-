output "vpc_id" {
  value = module.vpc.vpc_id
}

output "subnet_ids" {
  value = { for name, subnet in module.subnets : name => subnet.subnet_id }
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "application_instance_ids" {
  value = { for name, app in module.app : name => app.instance_id }
}

output "rds_endpoint" {
  value = module.database.db_endpoint
}

output "rds_secret_arn" {
  value     = module.database.master_user_secret_arn
  sensitive = true
}