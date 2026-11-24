output "state_bucket_name" {
  description = "Nom du bucket du state Terraform"
  value       = data.aws_s3_bucket.backend_bucket.id
}

