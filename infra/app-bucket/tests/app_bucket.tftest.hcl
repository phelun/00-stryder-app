mock_provider "aws" {}

run "secure_bucket_configuration" {
  command = apply

  assert {
    condition     = startswith(aws_s3_bucket.app.bucket, "stryder-app-")
    error_message = "The bucket name must use the stryder-app- prefix."
  }

  assert {
    condition     = var.aws_region == "eu-west-1"
    error_message = "The default AWS region must be eu-west-1."
  }

  assert {
    condition = (
      aws_s3_bucket_public_access_block.app.block_public_acls &&
      aws_s3_bucket_public_access_block.app.block_public_policy &&
      aws_s3_bucket_public_access_block.app.ignore_public_acls &&
      aws_s3_bucket_public_access_block.app.restrict_public_buckets
    )
    error_message = "Every S3 public-access-block control must be enabled."
  }

  assert {
    condition     = aws_s3_bucket_versioning.app.versioning_configuration[0].status == "Enabled"
    error_message = "S3 bucket versioning must be enabled."
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.app.rule).apply_server_side_encryption_by_default).sse_algorithm == "AES256"
    error_message = "The bucket must use AES256 server-side encryption."
  }

  assert {
    condition     = aws_s3_bucket_ownership_controls.app.rule[0].object_ownership == "BucketOwnerEnforced"
    error_message = "S3 object ownership must be BucketOwnerEnforced."
  }

  assert {
    condition = (
      aws_s3_bucket.app.tags["ManagedBy"] == "Terraform" &&
      aws_s3_bucket.app.tags["Project"] == "stryder-app" &&
      aws_s3_bucket.app.tags["Repository"] == "phelun/00-stryder-app"
    )
    error_message = "The bucket must contain all required project tags."
  }
}

run "reject_invalid_bucket_prefix" {
  command = plan

  variables {
    bucket_name = "invalid-bucket-name"
  }

  expect_failures = [var.bucket_name]
}
