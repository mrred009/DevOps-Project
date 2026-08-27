data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "deployment" {
  bucket = "devops-project-1-deployment-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name    = "devops-project-1-deployment"
    Project = "DevOps-Project-1"
  }
}

resource "aws_s3_bucket_public_access_block" "deployment" {
  bucket = aws_s3_bucket.deployment.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "deployment" {
  bucket = aws_s3_bucket.deployment.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

output "deployment_bucket" {
  description = "Private S3 deployment bucket"
  value       = aws_s3_bucket.deployment.bucket
}
