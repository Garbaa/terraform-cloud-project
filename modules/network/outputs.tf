output "vpc_id" {
  description = "ID du VPC"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "CIDR du VPC"
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "IDs des sous-réseaux publics"
  value       = aws_subnet.public[*].id
}

output "app_subnet_ids" {
  description = "IDs des sous-réseaux privés applicatifs"
  value       = aws_subnet.app[*].id
}

output "db_subnet_ids" {
  description = "IDs des sous-réseaux privés de base de données"
  value       = aws_subnet.db[*].id
}
