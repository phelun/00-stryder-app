variable "subscription_id" {
  description = "Azure subscription used by the lab."
  type        = string
  default     = "bb60c43f-ca96-49b6-8a00-908edcd17a4a"

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be an Azure subscription UUID."
  }
}

variable "location" {
  description = "Primary Azure region for the lab."
  type        = string
  default     = "uksouth"
}

variable "name_prefix" {
  description = "Common workload naming prefix."
  type        = string
  default     = "stryder-azure"
}

variable "state_storage_prefix" {
  description = "Globally unique storage account name prefix."
  type        = string
  default     = "stryderazure"

  validation {
    condition     = can(regex("^[a-z0-9]{3,18}$", var.state_storage_prefix))
    error_message = "state_storage_prefix must contain 3-18 lowercase letters or numbers."
  }
}

variable "github_repository" {
  description = "GitHub repository trusted by the managed identity."
  type        = string
  default     = "phelun/00-stryder-app"
}

variable "github_oidc_subject_prefix" {
  description = "GitHub immutable OIDC subject prefix containing owner and repository IDs."
  type        = string
  default     = "repo:phelun@22005062/00-stryder-app@1489051556"
}

variable "github_environment" {
  description = "Protected GitHub environment used by the apply workflow."
  type        = string
  default     = "azure-lab"
}

variable "budget_amount" {
  description = "Monthly budget in the Azure subscription billing currency."
  type        = number
  default     = 45

  validation {
    condition     = var.budget_amount > 0
    error_message = "budget_amount must be greater than zero."
  }
}

variable "budget_start_date" {
  description = "First day of the initial budget month in RFC3339 format."
  type        = string
  default     = "2026-12-01T00:00:00Z"
}

variable "bootstrap_operator_object_id" {
  description = "Stable Microsoft Entra object ID of the human bootstrap operator who needs state access."
  type        = string
  default     = "1bc72fda-0cba-44e6-b9d2-bf62c530de30"

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.bootstrap_operator_object_id))
    error_message = "bootstrap_operator_object_id must be a Microsoft Entra object UUID."
  }
}

variable "owner" {
  description = "Non-sensitive owner label applied to Azure resources."
  type        = string
  default     = "phelun"
}
