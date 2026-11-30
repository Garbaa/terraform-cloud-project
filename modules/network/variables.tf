variable "name_prefix" {
  type        = string
  description = "Préfixe de nommage (<projet>-<environnement>)"
}

variable "vpc_cidr" {
  type        = string
  description = "Bloc CIDR du VPC"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr doit être un bloc CIDR valide (ex. 10.20.0.0/16)."
  }
}

variable "azs" {
  type        = list(string)
  description = "Zones de disponibilité utilisées (au moins deux)"

  validation {
    condition     = length(var.azs) >= 2
    error_message = "Il faut au moins deux zones de disponibilité."
  }
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux publics (un par zone)"
}

variable "app_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux privés applicatifs (un par zone)"
}

variable "db_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux privés de base de données (un par zone)"
}

variable "tags" {
  type        = map(string)
  description = "Tags supplémentaires appliqués aux ressources"
  default     = {}
}
