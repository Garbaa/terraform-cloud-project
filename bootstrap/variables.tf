variable "aws_region" {
  type        = string
  description = "Region AWS de deploiement"
  default     = "us-east-1"
}

variable "state_bucket_name" {
  type        = string
  description = "Nom du bucket S3 pour le state Terraform (unique dans tout AWS)"
}

