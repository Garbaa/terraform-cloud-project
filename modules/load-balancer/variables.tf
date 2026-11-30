variable "name_prefix" {
  type        = string
  description = "Préfixe de nommage (<projet>-<environnement>)"

  validation {
    condition     = length(var.name_prefix) <= 28
    error_message = "name_prefix doit faire 28 caractères maximum (limite AWS de 32 pour les noms d'ALB et de Target Group)."
  }
}

variable "vpc_id" {
  type        = string
  description = "ID du VPC"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Sous-réseaux publics de l'ALB (au moins deux zones)"

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "Un ALB nécessite au moins deux sous-réseaux dans deux zones."
  }
}

variable "alb_sg_id" {
  type        = string
  description = "Security Group de l'ALB"
}

variable "app_port" {
  type        = number
  description = "Port des instances applicatives"
  default     = 80
}

variable "health_check_path" {
  type        = string
  description = "Chemin testé par le health check"
  default     = "/"
}

variable "tags" {
  type        = map(string)
  description = "Tags supplémentaires appliqués aux ressources"
  default     = {}
}
