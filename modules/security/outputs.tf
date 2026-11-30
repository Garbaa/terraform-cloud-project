output "alb_sg_id" {
  description = "ID du Security Group de l'ALB"
  value       = aws_security_group.alb.id
}

output "app_sg_id" {
  description = "ID du Security Group applicatif"
  value       = aws_security_group.app.id
}

output "db_sg_id" {
  description = "ID du Security Group de la base de données"
  value       = aws_security_group.db.id
}

output "instance_profile_name" {
  description = "Profil d'instance IAM à attacher aux instances"
  value       = var.instance_profile_name
}
