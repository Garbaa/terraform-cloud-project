variable "aws_region" {
  type        = string
  description = "Région AWS de déploiement"
  default     = "us-east-1"
}

variable "project_name" {
  type        = string
  description = "Préfixe de nommage du projet"
  default     = "cloud5"
}

variable "environment" {
  type        = string
  description = "Nom de l'environnement (dev, test ou prod)"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "L'environnement doit être dev, test ou prod."
  }
}

variable "owner" {
  type        = string
  description = "Propriétaire des ressources (tag Owner)"
}