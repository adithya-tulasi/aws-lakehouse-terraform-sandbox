resource "aws_s3_bucket" "lakehouse_bucket" {
  bucket = "${var.project_prefix}-${var.environment}-lakehouse"
}

resource "aws_s3_bucket_versioning" "lakehouse_bucket_versioning" {
  bucket = aws_s3_bucket.lakehouse_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "lakehouse_bucket_encryption" {
  bucket = aws_s3_bucket.lakehouse_bucket.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "lakehouse_bucket_public_access" {
  bucket                  = aws_s3_bucket.lakehouse_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_glue_catalog_database" "lakehouse_database" {
  name = "${replace(var.project_prefix, "-", "_")}_${var.environment}_db"
}

resource "aws_iam_role" "lakehouse_glue_role" {
  name = "${var.project_prefix}-${var.environment}-glue-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "lakehouse_glue_role_policy" {
  name = "${var.project_prefix}-${var.environment}-glue-role-policy"
  role = aws_iam_role.lakehouse_glue_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Effect = "Allow"
        Resource = [
          aws_s3_bucket.lakehouse_bucket.arn,
          "${aws_s3_bucket.lakehouse_bucket.arn}/*"
        ]
      }
    ]
  })
}