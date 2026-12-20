provider "aws" {
  region  = "us-east-1"
  profile = "terraform-lab"

  default_tags {
    tags = {
      Proyecto = "devops-journey"
      Entorno  = "lab-aws"
    }
  }
}

resource "aws_s3_bucket" "demo" {
  bucket        = "devops-journey-eduardo-lab01"
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "demo" {
  bucket = aws_s3_bucket.demo.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "demo" {
  bucket = aws_s3_bucket.demo.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
