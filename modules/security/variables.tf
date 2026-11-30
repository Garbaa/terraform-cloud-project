variable "name_prefix" {
  type        = string
  description = "Préfixe de nommage (<projet>-<environnement>)"
}

variable "vpc_id" {
  type        = string
  description = "ID du VPC dans lequel créer les Security Groups"
}

variable "app_port" {
  type        = number
  description = "Port Web des instances applicatives"
  default     = 80

  validation {
    condition     = var.app_port > 0 && var.app_port < 65536
    error_message = "app_port doit être compris entre 1 et 65535."
  }
}

variable "db_port" {
  type        = number
  description = "Port de la base de données (3306 pour MySQL)"
  default     = 3306

  validation {
    condition     = var.db_port > 0 && var.db_port < 65536
    error_message = "db_port doit être compris entre 1 et 65535."
  }
}

variable "instance_profile_name" {
  type        = string
  description = "Profil d'instance IAM existant attribué aux instances (LabInstanceProfile dans AWS Academy)"
  default     = "LabInstanceProfile"
}

variable "tags" {
  type        = map(string)
  description = "Tags supplémentaires appliqués aux ressources"
  default     = {}
}
