output "state_resource_group_name" {
  description = "Resource group containing the Terraform backend."
  value       = azurerm_resource_group.state.name
}

output "lab_resource_group_name" {
  description = "Resource group in which GitHub may manage lab resources."
  value       = azurerm_resource_group.lab.name
}

output "state_storage_account_name" {
  description = "Generated globally unique state storage account name."
  value       = azurerm_storage_account.state.name
}

output "state_container_name" {
  description = "Private Terraform state container name."
  value       = azurerm_storage_container.state.name
}

output "github_plan_managed_identity_client_id" {
  description = "Read-only client ID used by PR plan workflows."
  value       = azurerm_user_assigned_identity.plan.client_id
}

output "github_apply_managed_identity_client_id" {
  description = "Deployment client ID used by the protected apply workflow."
  value       = azurerm_user_assigned_identity.apply.client_id
}

output "github_repository_variables" {
  description = "Non-secret GitHub Actions repository variables required by the Azure workflows."
  value = {
    AZURE_APPLY_CLIENT_ID       = azurerm_user_assigned_identity.apply.client_id
    AZURE_PLAN_CLIENT_ID        = azurerm_user_assigned_identity.plan.client_id
    AZURE_SUBSCRIPTION_ID       = var.subscription_id
    AZURE_TENANT_ID             = data.azurerm_subscription.current.tenant_id
    AZURE_STATE_STORAGE_ACCOUNT = azurerm_storage_account.state.name
  }
}
