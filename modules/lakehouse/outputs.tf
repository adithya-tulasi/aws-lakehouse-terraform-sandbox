output "lakehouse_bucket_name" {
  value = aws_s3_bucket.lakehouse_bucket.id
}

output "lakehouse_bucket_arn" {
  value = aws_s3_bucket.lakehouse_bucket.arn
}

output "lakehouse_database_name" {
  value = aws_glue_catalog_database.lakehouse_database.name
}

output "lakehouse_glue_role_arn" {
  value = aws_iam_role.lakehouse_glue_role.arn
}