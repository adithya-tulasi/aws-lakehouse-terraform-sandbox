# Production remote state blueprint: S3 encryption + DynamoDB state locking to prevent concurrent state corruption (commented out for local validation).
/*
terraform {
    backend "s3" {
        bucket = "terraform-state"
        key    = "lakehouse/prod/terraform.tfstate"
        region = "us-east-1"
        encrypt = true
        dynamodb_table = "terraform-state-locks"
    }
}
*/