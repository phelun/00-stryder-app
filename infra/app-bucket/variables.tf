variable "aws_region" {
  description = "AWS region in which to create the application bucket."
  type        = string
  default     = "eu-west-1"
}

variable "bucket_name" {
  description = "Globally unique name for the application bucket."
  type        = string
  default     = "stryder-app-658951324167-eu-west-1"

  validation {
    condition     = startswith(var.bucket_name, "stryder-app-")
    error_message = "bucket_name must start with stryder-app- to match the IAM policy."
  }
}
