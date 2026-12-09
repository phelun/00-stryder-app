output "aws_account_id" {
  description = "AWS account receiving GitHub Actions federation."
  value       = data.aws_caller_identity.current.account_id
}

output "github_actions_role_arn" {
  description = "IAM role ARN to configure in GitHub Actions."
  value       = aws_iam_role.github_actions.arn
}

output "github_actions_plan_role_arn" {
  description = "Read-only IAM role ARN used for pull-request plans."
  value       = aws_iam_role.github_actions_plan.arn
}
