locals {
  medallion_layers = toset([
    "bronze",
    "silver",
    "gold",
    "quarantine"
  ])
}

resource "aws_glue_catalog_table" "medallion_tables" {
  for_each      = local.medallion_layers
  name          = "claims_${each.value}"
  database_name = aws_glue_catalog_database.lakehouse_database.name
  table_type    = "EXTERNAL_TABLE"
  storage_descriptor {
    location      = "s3://${aws_s3_bucket.lakehouse_bucket.id}/${each.value}/"
    input_format  = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat"
    ser_de_info {
      name                  = "claims_${each.value}_serde"
      serialization_library = "org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe"
    }
  }
}

resource "aws_s3_object" "medallion_folders" {
  for_each = local.medallion_layers
  bucket   = aws_s3_bucket.lakehouse_bucket.id
  key      = "${each.value}/"
}