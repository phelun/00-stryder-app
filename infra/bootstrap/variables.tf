variable "aws_region" {
  description = "AWS region for the state bucket."
  type        = string
  default     = "eu-west-1"
}

variable "state_bucket_name" {
  description = "Existing S3 bucket used for Terraform state."
  type        = string
  default     = "vpc-states"
}

variable "github_repository" {
  description = "GitHub repository allowed to federate into AWS."
  type        = string
  default     = "phelun/00-stryder-app"
}

variable "github_oidc_subject_prefix" {
  description = "Immutable GitHub OIDC subject prefix for this repository."
  type        = string
  default     = "repo:phelun@22005062/00-stryder-app@1489051556"
}

variable "github_role_name" {
  description = "Name of the IAM role assumed by GitHub Actions."
  type        = string
  default     = "stryder-github-actions-terraform"
}

variable "github_plan_role_name" {
  description = "Name of the read-only IAM role used for pull-request plans."
  type        = string
  default     = "stryder-github-actions-terraform-plan"
}
