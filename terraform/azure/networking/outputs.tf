output "virtual_network" {
  description = "Lab virtual network details."
  value = {
    id            = azurerm_virtual_network.lab.id
    name          = azurerm_virtual_network.lab.name
    address_space = azurerm_virtual_network.lab.address_space
  }
}

output "subnets" {
  description = "Subnet IDs and address prefixes consumed by later phases."
  value = {
    aks = {
      id               = azurerm_subnet.aks.id
      address_prefixes = azurerm_subnet.aks.address_prefixes
    }
    ingress = {
      id               = azurerm_subnet.ingress.id
      address_prefixes = azurerm_subnet.ingress.address_prefixes
    }
    private_endpoints = {
      id               = azurerm_subnet.private_endpoints.id
      address_prefixes = azurerm_subnet.private_endpoints.address_prefixes
    }
  }
}

output "network_security_group_ids" {
  description = "NSG IDs associated with each subnet."
  value = {
    aks               = azurerm_network_security_group.aks.id
    ingress           = azurerm_network_security_group.ingress.id
    private_endpoints = azurerm_network_security_group.private_endpoints.id
  }
}

output "outbound_route_table_id" {
  description = "Route table used by AKS and ingress subnets."
  value       = azurerm_route_table.outbound.id
}
