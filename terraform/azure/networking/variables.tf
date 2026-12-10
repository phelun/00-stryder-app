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

variable "resource_group_name" {
  description = "Existing lab resource group created by the bootstrap root."
  type        = string
  default     = "rg-stryder-azure-lab-uksouth"
}

variable "vnet_address_space" {
  description = "Address space allocated to the lab VNet."
  type        = list(string)
  default     = ["10.40.0.0/16"]
}

variable "aks_subnet_prefixes" {
  description = "Address prefixes allocated to AKS nodes."
  type        = list(string)
  default     = ["10.40.0.0/22"]
}

variable "ingress_subnet_prefixes" {
  description = "Address prefixes allocated to internal ingress frontends."
  type        = list(string)
  default     = ["10.40.4.0/24"]
}

variable "private_endpoint_subnet_prefixes" {
  description = "Address prefixes allocated to private endpoints."
  type        = list(string)
  default     = ["10.40.5.0/24"]
}

variable "github_repository" {
  description = "Repository recorded in resource tags."
  type        = string
  default     = "phelun/00-stryder-app"
}

variable "owner" {
  description = "Non-sensitive owner label applied to Azure resources."
  type        = string
  default     = "phelun"
}
