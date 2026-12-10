output "resource_group_name" {
  description = "Resource group containing ACR and AKS."
  value       = data.azurerm_resource_group.lab.name
}

output "acr" {
  description = "Container registry details used by build and smoke-test workflows."
  value = {
    id           = azurerm_container_registry.lab.id
    name         = azurerm_container_registry.lab.name
    login_server = azurerm_container_registry.lab.login_server
  }
}

output "aks" {
  description = "AKS details used to connect kubectl."
  value = {
    id                  = azurerm_kubernetes_cluster.lab.id
    name                = azurerm_kubernetes_cluster.lab.name
    node_resource_group = azurerm_kubernetes_cluster.lab.node_resource_group
    oidc_issuer_url     = azurerm_kubernetes_cluster.lab.oidc_issuer_url
  }
}

output "kubectl_connect_commands" {
  description = "Commands for an authorized operator to connect kubectl using Azure CLI credentials."
  value = [
    "az aks get-credentials --resource-group ${data.azurerm_resource_group.lab.name} --name ${azurerm_kubernetes_cluster.lab.name} --overwrite-existing",
    "kubelogin convert-kubeconfig -l azurecli",
    "kubectl get nodes",
  ]
}
