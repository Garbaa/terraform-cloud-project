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

variable "vpc_cidr" {
  type        = string
  description = "Bloc réseau principal"
  default     = "10.20.0.0/16"
}

variable "azs" {
  type        = list(string)
  description = "Zones de disponibilité"
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux publics"
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "app_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux privés applicatifs"
  default     = ["10.20.11.0/24", "10.20.12.0/24"]
}

variable "db_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux privés DB"
  default     = ["10.20.21.0/24", "10.20.22.0/24"]
}

variable "instance_type" {
  type        = string
  description = "Type d'instance"
  default     = "t3.micro"
}

variable "min_size" {
  type        = number
  description = "Nombre minimal d'instances"
  default     = 2
}

variable "max_size" {
  type        = number
  description = "Nombre maximal d'instances"
  default     = 4
}

variable "desired_capacity" {
  type        = number
  description = "Nombre d'instances souhaité"
  default     = 2
}

variable "db_instance_class" {
  type        = string
  description = "Classe RDS"
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  type        = bool
  description = "Base en Multi-AZ"
  default     = false
}