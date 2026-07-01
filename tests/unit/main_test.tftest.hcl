# Unit tests for tf-atom-s3-bucket-aws
#
# Plan-only, mock-provider tests — no real AWS calls are made.
# Run with:      terraform init -backend=false && terraform test
# Run verbose:   terraform test -verbose

mock_provider "aws" {}

# Standard tf-label context + module-specific inputs shared by all runs.
variables {
  namespace = "eg"
  stage     = "test"
  name      = "thing"
}

# ---------------------------------------------------------------------------
# When enabled, the atom creates the bucket and exposes its identifiers.
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = length(aws_s3_bucket.this) == 1
    error_message = "Exactly one aws_s3_bucket should be created when enabled"
  }

  assert {
    condition     = aws_s3_bucket.this[0].bucket == "eg-test-thing"
    error_message = "Bucket name must follow the tf-label id (namespace-stage-name)"
  }

  assert {
    condition     = output.enabled == true
    error_message = "enabled output must be true when the module is enabled"
  }
}

# ---------------------------------------------------------------------------
# When disabled, the atom creates nothing and its outputs are null.
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_s3_bucket.this) == 0
    error_message = "No aws_s3_bucket should be created when enabled = false"
  }

  assert {
    condition     = output.bucket_arn == null
    error_message = "bucket_arn output must be null when the module is disabled"
  }

  assert {
    condition     = output.enabled == false
    error_message = "enabled output must be false when the module is disabled"
  }
}

# ---------------------------------------------------------------------------
# force_destroy is a plain input and flows through to the resource.
# ---------------------------------------------------------------------------
run "force_destroy_flows_through" {
  command = plan

  variables {
    force_destroy = true
  }

  assert {
    condition     = aws_s3_bucket.this[0].force_destroy == true
    error_message = "force_destroy input must propagate to the aws_s3_bucket resource"
  }
}
