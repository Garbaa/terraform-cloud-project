output "alb_dns_name" {
  description = "Nom DNS public de l'ALB"
  value       = aws_lb.this.dns_name
}

output "alb_arn" {
  description = "ARN de l'ALB"
  value       = aws_lb.this.arn
}

output "target_group_arn" {
  description = "ARN du Target Group (utilisé par l'Auto Scaling Group)"
  value       = aws_lb_target_group.app.arn
}
