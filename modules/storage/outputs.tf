output "bucket_name" {
  description = "Nom du bucket de stockage"
  value       = data.aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "ARN du bucket de stockage"
  value       = data.aws_s3_bucket.this.arn
}
