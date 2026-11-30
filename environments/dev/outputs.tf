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
