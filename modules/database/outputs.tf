output "db_endpoint" {
  description = "Adresse de connexion de la base (accessible uniquement depuis le VPC)"
  value       = aws_db_instance.this.address
}

output "db_username" {
  description = "Utilisateur administrateur de la base"
  value       = aws_db_instance.this.username
}

output "db_password_param" {
  description = "Nom du paramètre SSM (SecureString) contenant le mot de passe"
  value       = aws_ssm_parameter.db_password.name
}

output "db_port" {
  description = "Port de la base"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Nom de la base"
  value       = aws_db_instance.this.db_name
}

output "db_password" {
  description = "Mot de passe administrateur (sensible, masqué dans les sorties)"
  value       = random_password.db.result
  sensitive   = true
}
