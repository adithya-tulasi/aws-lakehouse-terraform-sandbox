module "lakehouse" {
  source = "../../modules/lakehouse"

  project_prefix = var.project_prefix
  environment    = var.environment
}