# AWS Lakehouse Terraform Sandbox

Modular Terraform Infrastructure as Code (IaC) provisioning AWS data lakehouse storage, metadata catalog, medallion tables, and least-privilege IAM permissions with isolated `dev` and `prod` environments.

## Repository Structure
- **`modules/lakehouse/`**: Reusable Terraform module provisioning:
  - **Amazon S3 Lakehouse Bucket (`aws_s3_bucket`)**: Configured with versioning, `AES256` server-side encryption, full public access blocking, and `for_each` medallion prefixes (`bronze/`, `silver/`, `gold/`, `quarantine/`).
  - **AWS Glue Data Catalog (`aws_glue_catalog_database` & `aws_glue_catalog_table`)**: Normalized catalog database (`<project_prefix>_<environment>_db`) and external Parquet tables (`claims_bronze`, `claims_silver`, `claims_gold`, `claims_quarantine`) created via `for_each`.
  - **Least-Privilege IAM Role (`aws_iam_role` & `aws_iam_role_policy`)**: Service role assumable by `glue.amazonaws.com` with S3 read/write/list/delete permissions scoped strictly to the lakehouse bucket ARN.
- **`environments/{dev,prod}/`**: Environment-isolated root configurations with dedicated `terraform.tfvars`, environment-locked variable validation, and S3 + DynamoDB remote state locking blueprints (`backend.tf`).

## Quickstart

```bash
# 1. Navigate to the target environment directory
cd environments/dev

# 2. Initialize provider plugins and validate HCL syntax
terraform init
terraform validate

# 3. Preview execution plan offline (with dummy AWS credentials)
export AWS_ACCESS_KEY_ID="test"
export AWS_SECRET_ACCESS_KEY="test"
terraform plan -refresh=false
```

## Inputs & Outputs
- **Module Inputs (`modules/lakehouse/variables.tf`):** `project_prefix` (required), `aws_region` (default: `us-east-1`), `environment` (default: `dev`; validated against `dev`, `staging`, `prod`).
- **Environment Outputs (`environments/<env>/outputs.tf`):** Exports `lakehouse_outputs` (`lakehouse_bucket_name`, `lakehouse_bucket_arn`, `lakehouse_database_name`, `lakehouse_glue_role_arn`).
