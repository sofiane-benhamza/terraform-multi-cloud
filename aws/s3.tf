variable "bucket_name" {}
variable "block_acls" {}
variable "block_policy" {}
variable "ignore_acls" {}
variable "restrict_buckets" {}

resource "aws_s3_bucket" "static_website_bucket" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_public_access_block" "public_access_block_config" {
  bucket = aws_s3_bucket.static_website_bucket.id

  block_public_acls       = var.block_acls
  block_public_policy     = var.block_policy
  ignore_public_acls      = var.ignore_acls
  restrict_public_buckets = var.restrict_buckets
}
