package main

import rego.v1

required_controls := {
  "block_public_acls",
  "block_public_policy",
  "ignore_public_acls",
  "restrict_public_buckets",
}

s3_buckets contains resource if {
  some resource in input.resource_changes
  resource.type == "aws_s3_bucket"
  resource.change.actions != ["delete"]
}

public_access_blocks contains resource if {
  some resource in input.resource_changes
  resource.type == "aws_s3_bucket_public_access_block"
  resource.change.actions != ["delete"]
}

deny contains message if {
  count(s3_buckets) > count(public_access_blocks)
  message := "Every managed S3 bucket must have an aws_s3_bucket_public_access_block resource."
}

deny contains message if {
  some resource in public_access_blocks
  some control in required_controls
  object.get(resource.change.after, control, false) != true
  message := sprintf("%s must set %s to true.", [resource.address, control])
}
