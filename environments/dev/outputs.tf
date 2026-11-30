output "vpc_id" {
  description = "ID du VPC dev"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Sous-réseaux publics"
  value       = module.network.public_subnet_ids
}

output "app_subnet_ids" {
  description = "Sous-réseaux privés applicatifs"
  value       = module.network.app_subnet_ids
}

output "db_subnet_ids" {
  description = "Sous-réseaux privés DB"
  value       = module.network.db_subnet_ids
}

output "alb_sg_id" {
  description = "Security Group de l'ALB"
  value       = module.security.alb_sg_id
}

output "app_sg_id" {
  description = "Security Group applicatif"
  value       = module.security.app_sg_id
}

output "db_sg_id" {
  description = "Security Group de la base"
  value       = module.security.db_sg_id
}

output "alb_url" {
  description = "URL publique de l'application"
  value       = "http://${module.load_balancer.alb_dns_name}"
}

output "asg_name" {
  description = "Auto Scaling Group"
  value       = module.compute.asg_name
}

output "db_endpoint" {
  description = "Adresse privée de la base RDS"
  value       = module.database.db_endpoint
}

output "db_password" {
  description = "Mot de passe de la base (masqué ; terraform output -raw db_password pour le lire)"
  value       = module.database.db_password
  sensitive   = true
}

output "storage_bucket" {
  description = "Bucket S3 de stockage"
  value       = module.storage.bucket_name
}
