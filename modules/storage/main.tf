# Suffixe aléatoire : les noms de buckets S3 sont uniques au niveau mondial
resource "random_id" "suffix" {
  byte_length = 3
}

locals {
  bucket_name = "${var.name_prefix}-storage-${random_id.suffix.hex}"

  # Tags au format de l'AWS CLI : TagSet=[{Key=k,Value=v},...]
  tag_set = join(",", [
    for k, v in merge(var.tags, { Name = local.bucket_name }) : "{Key=${k},Value=${v}}"
  ])
}

# Création du bucket.
# Le Learner Lab refuse s3:GetBucketObjectLockConfiguration, que la ressource
# aws_s3_bucket appelle systématiquement : la création échoue avec elle.
# Le bucket est donc créé et supprimé par l'AWS CLI, piloté par Terraform,
# puis tous ses réglages sont gérés par des ressources Terraform classiques.
resource "terraform_data" "bucket" {
  input = {
    name   = local.bucket_name
    region = var.aws_region
  }

  provisioner "local-exec" {
    command = "aws s3api create-bucket --bucket ${self.input.name} --region ${self.input.region}"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "aws s3 rb s3://${self.input.name} --force --region ${self.input.region}"
  }
}

# Tags du bucket : réappliqués automatiquement si les tags changent.
# Pas de guillemets : la valeur ne contient ni espace ni caractère spécial
# (validé dans variables.tf), ce qui fonctionne avec cmd (Windows) et sh (Linux / CI).
resource "terraform_data" "bucket_tags" {
  triggers_replace = [local.tag_set]

  provisioner "local-exec" {
    command = "aws s3api put-bucket-tagging --bucket ${local.bucket_name} --region ${var.aws_region} --tagging TagSet=[${local.tag_set}]"
  }

  depends_on = [terraform_data.bucket]
}

data "aws_s3_bucket" "this" {
  bucket = local.bucket_name

  depends_on = [terraform_data.bucket]
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = data.aws_s3_bucket.this.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = data.aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = data.aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = data.aws_s3_bucket.this.id

  rule {
    id     = "expire-old-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  rule {
    id     = "logs-to-infrequent-access"
    status = "Enabled"

    filter {
      prefix = "logs/"
    }

    transition {
      days          = var.logs_transition_days
      storage_class = "STANDARD_IA"
    }
  }

  depends_on = [aws_s3_bucket_versioning.this]
}

resource "aws_s3_bucket_policy" "https_only" {
  bucket = data.aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource = [
        data.aws_s3_bucket.this.arn,
        "${data.aws_s3_bucket.this.arn}/*"
      ]
      Condition = {
        Bool = { "aws:SecureTransport" = "false" }
      }
    }]
  })

  depends_on = [aws_s3_bucket_public_access_block.this]
}
