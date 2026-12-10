mock_provider "azurerm" {}

run "phase_2_network_contract" {
  command = plan

  assert {
    condition     = length(azurerm_virtual_network.lab.address_space) == 1 && one(azurerm_virtual_network.lab.address_space) == "10.40.0.0/16"
    error_message = "The lab VNet must use 10.40.0.0/16."
  }

  assert {
    condition     = length(azurerm_subnet.aks.address_prefixes) == 1 && one(azurerm_subnet.aks.address_prefixes) == "10.40.0.0/22"
    error_message = "The AKS subnet must use 10.40.0.0/22."
  }

  assert {
    condition     = length(azurerm_subnet.ingress.address_prefixes) == 1 && one(azurerm_subnet.ingress.address_prefixes) == "10.40.4.0/24"
    error_message = "The ingress subnet must use 10.40.4.0/24."
  }

  assert {
    condition     = length(azurerm_subnet.private_endpoints.address_prefixes) == 1 && one(azurerm_subnet.private_endpoints.address_prefixes) == "10.40.5.0/24"
    error_message = "The private-endpoint subnet must use 10.40.5.0/24."
  }

  assert {
    condition     = azurerm_subnet.private_endpoints.default_outbound_access_enabled == false
    error_message = "The private-endpoint subnet must not receive default outbound access."
  }
}
