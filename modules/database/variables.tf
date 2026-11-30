variable "name_prefix" {
  type        = string
  description = "Préfixe de nommage (<projet>-<environnement>)"
}

variable "db_subnet_ids" {
  type        = list(string)
  description = "Sous-réseaux privés dédiés à la base (au moins deux zones)"

  validation {
    condition     = length(var.db_subnet_ids) >= 2
    error_message = "Un DB subnet group RDS nécessite au moins deux sous-réseaux dans deux zones."
  }
}

variable "db_sg_id" {
  type        = string
  description = "Security Group de la base de données"
}

variable "db_instance_class" {
  type        = string
  description = "Classe d'instance RDS"
  default     = "db.t3.micro"

  validation {
    condition     = can(regex("^db\\.t[34]g?\\.(micro|small|medium)$", var.db_instance_class))
    error_message = "Utiliser une classe db.t3/db.t4g micro à medium (limite du Learner Lab et maîtrise des coûts)."
  }
}

variable "db_name" {
  type        = string
  description = "Nom de la base créée au démarrage"
  default     = "appdb"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,63}$", var.db_name))
    error_message = "db_name doit commencer par une lettre et ne contenir que lettres, chiffres et _."
  }
}

variable "db_username" {
  type        = string
  description = "Utilisateur administrateur de la base"
  default     = "dbadmin"
}

variable "allocated_storage" {
  type        = number
  description = "Stockage alloué en Go"
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20 && var.allocated_storage <= 100
    error_message = "allocated_storage doit être compris entre 20 et 100 Go."
  }
}

variable "multi_az" {
  type        = bool
  description = "Déploiement Multi-AZ (recommandé en prod, désactivé en dev pour le coût)"
  default     = false
}

variable "backup_retention_days" {
  type        = number
  description = "Durée de conservation des sauvegardes automatiques (jours)"
  default     = 1
}

variable "tags" {
  type        = map(string)
  description = "Tags supplémentaires appliqués aux ressources"
  default     = {}
}
