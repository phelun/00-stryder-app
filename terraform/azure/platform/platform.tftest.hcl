mock_provider "azurerm" {}

override_data {
  target = data.azurerm_resource_group.lab
  values = {
    id       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-stryder-azure-lab-uksouth"
    name     = "rg-stryder-azure-lab-uksouth"
    location = "uksouth"
  }
}

override_data {
  target = data.azurerm_virtual_network.lab
  values = {
    id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-stryder-azure-lab-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-stryder-azure-uksouth"
    name = "vnet-stryder-azure-uksouth"
  }
}

override_data {
  target = data.azurerm_subnet.aks
  values = {
    id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-stryder-azure-lab-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-stryder-azure-uksouth/subnets/snet-aks"
    name = "snet-aks"
  }
}

override_resource {
  target = azurerm_container_registry.lab
  values = {
    id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-stryder-azure-lab-uksouth/providers/Microsoft.ContainerRegistry/registries/acrstryderazurejmvju4"
    login_server = "acrstryderazurejmvju4.azurecr.io"
  }
}

override_resource {
  target = azurerm_kubernetes_cluster.lab
  values = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-stryder-azure-lab-uksouth/providers/Microsoft.ContainerService/managedClusters/aks-stryder-azure-uksouth"
  }
}

override_resource {
  target = azurerm_user_assigned_identity.control_plane
  values = {
    id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-stryder-azure-lab-uksouth/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-stryder-azure-aks-control-plane-uksouth"
    client_id    = "11111111-1111-1111-1111-111111111111"
    principal_id = "22222222-2222-2222-2222-222222222222"
  }
}

override_resource {
  target = azurerm_user_assigned_identity.kubelet
  values = {
    id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-stryder-azure-lab-uksouth/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-stryder-azure-aks-kubelet-uksouth"
    client_id    = "33333333-3333-3333-3333-333333333333"
    principal_id = "44444444-4444-4444-4444-444444444444"
  }
}

run "phase_3_platform_contract" {
  command = plan

  assert {
    condition     = azurerm_container_registry.lab.sku == "Basic" && !azurerm_container_registry.lab.admin_enabled
    error_message = "ACR must use the Basic SKU with the admin account disabled."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.lab.default_node_pool[0].node_count == 1 && azurerm_kubernetes_cluster.lab.default_node_pool[0].vm_size == "Standard_B2s_v2" && !azurerm_kubernetes_cluster.lab.default_node_pool[0].node_public_ip_enabled
    error_message = "The default lab pool must use one Standard_B2s_v2 node without a public IP."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.lab.network_profile[0].network_plugin == "azure" && azurerm_kubernetes_cluster.lab.network_profile[0].network_plugin_mode == "overlay"
    error_message = "AKS must use Azure CNI Overlay."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.lab.network_profile[0].network_data_plane == "cilium" && azurerm_kubernetes_cluster.lab.network_profile[0].network_policy == "cilium"
    error_message = "AKS must use Cilium for the data plane and network policy."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.lab.oidc_issuer_enabled && azurerm_kubernetes_cluster.lab.workload_identity_enabled
    error_message = "OIDC issuer and Azure Workload Identity must be enabled."
  }

  assert {
    condition     = azurerm_role_assignment.control_plane_kubelet_identity_operator.role_definition_name == "Managed Identity Operator"
    error_message = "The control-plane identity must be able to assign the custom kubelet identity."
  }
}
