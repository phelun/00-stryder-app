variable "subscription_id" {
  description = "Azure subscription used by the lab."
  type        = string
  default     = "bb60c43f-ca96-49b6-8a00-908edcd17a4a"

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be an Azure subscription UUID."
  }
}

variable "tenant_id" {
  description = "Microsoft Entra tenant used for AKS Azure RBAC."
  type        = string
  default     = "e2de29a8-d77a-456c-b5c2-e93f91802f02"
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

variable "virtual_network_name" {
  description = "Existing Phase 2 virtual network."
  type        = string
  default     = "vnet-stryder-azure-uksouth"
}

variable "aks_subnet_name" {
  description = "Existing subnet used by AKS nodes."
  type        = string
  default     = "snet-aks"
}

variable "acr_name" {
  description = "Globally unique Azure Container Registry name."
  type        = string
  default     = "acrstryderazurejmvju4"

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_name))
    error_message = "acr_name must contain 5-50 alphanumeric characters."
  }
}

variable "node_vm_size" {
  description = "VM size for the minimal AKS system node pool."
  type        = string
  default     = "Standard_B2s_v2"
}

variable "node_count" {
  description = "Fixed node count for the minimal AKS system node pool."
  type        = number
  default     = 1

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 3
    error_message = "node_count must be between 1 and 3 for this lab."
  }
}

variable "kubernetes_version" {
  description = "Optional AKS version; null lets Azure select the current default."
  type        = string
  default     = null
}

variable "pod_cidr" {
  description = "Non-overlapping Azure CNI Overlay pod address space."
  type        = string
  default     = "10.244.0.0/16"
}

variable "service_cidr" {
  description = "Non-overlapping Kubernetes service address space."
  type        = string
  default     = "10.0.0.0/16"
}

variable "dns_service_ip" {
  description = "Kubernetes DNS service address inside service_cidr."
  type        = string
  default     = "10.0.0.10"
}

variable "bootstrap_operator_object_id" {
  description = "Microsoft Entra object ID granted AKS RBAC cluster-admin access."
  type        = string
  default     = "1bc72fda-0cba-44e6-b9d2-bf62c530de30"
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
