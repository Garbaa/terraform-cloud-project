variable "name_prefix" {
  type        = string
  description = "Préfixe de nommage (<projet>-<environnement>)"
}

variable "app_subnet_ids" {
  type        = list(string)
  description = "Sous-réseaux privés applicatifs (au moins deux zones)"

  validation {
    condition     = length(var.app_subnet_ids) >= 2
    error_message = "Il faut au moins deux sous-réseaux pour répartir les instances sur deux zones."
  }
}

variable "app_sg_id" {
  type        = string
  description = "Security Group des instances"
}

variable "target_group_arn" {
  type        = string
  description = "Target Group de l'ALB"
}

variable "instance_profile_name" {
  type        = string
  description = "Profil d'instance IAM (LabInstanceProfile dans AWS Academy)"
}

variable "instance_type" {
  type        = string
  description = "Type d'instance EC2"
  default     = "t3.micro"

  validation {
    condition     = can(regex("^t[23]\\.(nano|micro|small|medium)$", var.instance_type))
    error_message = "Utiliser un type t2/t3 nano à medium (limite du Learner Lab et maîtrise des coûts)."
  }
}

variable "min_size" {
  type        = number
  description = "Nombre minimal d'instances"
  default     = 2

  validation {
    condition     = var.min_size >= 2
    error_message = "Au moins deux instances pour la haute disponibilité."
  }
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

variable "cpu_target" {
  type        = number
  description = "Cible d'utilisation CPU (%) de la politique de scaling"
  default     = 50
}

variable "tags" {
  type        = map(string)
  description = "Tags propagés aux instances"
  default     = {}
}
