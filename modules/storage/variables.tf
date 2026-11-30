variable "name_prefix" {
  type        = string
  description = "Préfixe de nommage (<projet>-<environnement>)"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,40}$", var.name_prefix))
    error_message = "name_prefix doit contenir uniquement minuscules, chiffres et tirets (règles de nommage S3)."
  }
}

variable "aws_region" {
  type        = string
  description = "Région du bucket"
}

variable "noncurrent_expiration_days" {
  type        = number
  description = "Suppression des anciennes versions d'objets après ce nombre de jours"
  default     = 30

  validation {
    condition     = var.noncurrent_expiration_days >= 1
    error_message = "noncurrent_expiration_days doit être supérieur ou égal à 1."
  }
}

variable "logs_transition_days" {
  type        = number
  description = "Passage des objets du préfixe logs/ en stockage STANDARD_IA après ce nombre de jours"
  default     = 30

  validation {
    condition     = var.logs_transition_days >= 30
    error_message = "STANDARD_IA impose au moins 30 jours."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags appliqués au bucket (valeurs sans espace ni virgule)"
  default     = {}

  validation {
    condition     = alltrue([for k, v in var.tags : can(regex("^[A-Za-z0-9_.:/@+-]+$", "${k}${v}"))])
    error_message = "Les clés et valeurs de tags doivent être sans espace ni virgule (transmises à l'AWS CLI)."
  }
}
