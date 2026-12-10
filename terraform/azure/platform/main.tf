data "azurerm_resource_group" "lab" {
  name = var.resource_group_name
}

data "azurerm_virtual_network" "lab" {
  name                = var.virtual_network_name
  resource_group_name = data.azurerm_resource_group.lab.name
}

data "azurerm_subnet" "aks" {
  name                 = var.aks_subnet_name
  virtual_network_name = data.azurerm_virtual_network.lab.name
  resource_group_name  = data.azurerm_resource_group.lab.name
}

# Public access keeps ACR reachable from GitHub-hosted runners in this lab.
# Authentication remains Entra/managed-identity only: admin and anonymous pull
# are disabled. A private endpoint is intentionally deferred to a later phase.
#trivy:ignore:AVD-AZU-0036
resource "azurerm_container_registry" "lab" {
  #checkov:skip=CKV_AZURE_139:GitHub-hosted runners require the public endpoint during the minimal lab phase.
  #checkov:skip=CKV_AZURE_164:Geo-replication requires Premium and is disproportionate for a disposable single-region lab.
  #checkov:skip=CKV_AZURE_165:Content trust is a Premium-only feature and is deferred to the supply-chain phase.
  #checkov:skip=CKV_AZURE_166:Quarantine is a Premium-only feature and is deferred to the supply-chain phase.
  #checkov:skip=CKV_AZURE_167:Retention is a Premium-only feature and is deferred to the supply-chain phase.
  #checkov:skip=CKV_AZURE_163:Registry vulnerability scanning requires paid Defender and is deferred to the supply-chain phase.
  #checkov:skip=CKV_AZURE_233:Zone redundancy requires Premium and is outside the lab cost ceiling.
  #checkov:skip=CKV2_AZURE_28:A private endpoint would be unreachable from GitHub-hosted runners in this phase.
  name                          = var.acr_name
  resource_group_name           = data.azurerm_resource_group.lab.name
  location                      = data.azurerm_resource_group.lab.location
  sku                           = "Basic"
  admin_enabled                 = false
  anonymous_pull_enabled        = false
  public_network_access_enabled = true
  tags                          = local.tags
}

resource "azurerm_user_assigned_identity" "control_plane" {
  name                = "id-${var.name_prefix}-aks-control-plane-${var.location}"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name
  tags                = local.tags
}

resource "azurerm_user_assigned_identity" "kubelet" {
  name                = "id-${var.name_prefix}-aks-kubelet-${var.location}"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name
  tags                = local.tags
}

resource "azurerm_role_assignment" "aks_subnet_network_contributor" {
  scope                            = data.azurerm_subnet.aks.id
  role_definition_name             = "Network Contributor"
  principal_id                     = azurerm_user_assigned_identity.control_plane.principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}

# AKS must be able to attach the separately managed kubelet identity to the
# cluster. This role is deliberately scoped to that single identity.
resource "azurerm_role_assignment" "control_plane_kubelet_identity_operator" {
  scope                            = azurerm_user_assigned_identity.kubelet.id
  role_definition_name             = "Managed Identity Operator"
  principal_id                     = azurerm_user_assigned_identity.control_plane.principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}

# Nodes have private VNet addresses and no public IPs. The API server remains
# public so GitHub-hosted runners and the operator laptop can connect using
# Microsoft Entra authentication; a fully private control plane needs a
# network-connected runner and is deliberately deferred.
#trivy:ignore:AZU-0041
resource "azurerm_kubernetes_cluster" "lab" {
  #checkov:skip=CKV_AZURE_115:A private API server requires a private/self-hosted runner; nodes themselves have no public IPs.
  #checkov:skip=CKV_AZURE_116:Azure Policy is deferred until policy definitions are introduced in the governance phase.
  #checkov:skip=CKV_AZURE_117:Paid Defender integration is deferred to stay within the learning-lab budget.
  #checkov:skip=CKV_AZURE_172:Secret Store CSI rotation is introduced with Key Vault in a later phase.
  #checkov:skip=CKV_AZURE_227:Customer-managed key encryption is disproportionate for this disposable lab.
  #checkov:skip=CKV_AZURE_170:The AKS Free tier is an explicit cost choice for this disposable lab.
  #checkov:skip=CKV_AZURE_226:The budget node SKU uses a managed 32 GiB OS disk instead of depending on temporary-disk capacity.
  #checkov:skip=CKV_AZURE_6:GitHub-hosted runner egress addresses are dynamic; API access still requires Entra authentication.
  #checkov:skip=CKV_AZURE_4:Paid Log Analytics ingestion is deferred to the observability phase.
  #checkov:skip=CKV_AZURE_171:AzureRM 5 uses automatic_upgrade_channel, which is set to patch below but this scanner release checks the legacy field name.
  name                = local.aks_name
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name
  dns_prefix          = replace(local.aks_name, "_", "-")
  kubernetes_version  = var.kubernetes_version

  sku_tier                          = "Free"
  role_based_access_control_enabled = true
  local_account_disabled            = true
  oidc_issuer_enabled               = true
  workload_identity_enabled         = true
  private_cluster_enabled           = false
  run_command_enabled               = true
  automatic_upgrade_channel         = "patch"
  node_os_upgrade_channel           = "NodeImage"

  default_node_pool {
    name                         = "system"
    vm_size                      = var.node_vm_size
    node_count                   = var.node_count
    vnet_subnet_id               = data.azurerm_subnet.aks.id
    node_public_ip_enabled       = false
    only_critical_addons_enabled = false
    os_disk_type                 = "Managed"
    os_disk_size_gb              = 32
    max_pods                     = 50
    temporary_name_for_rotation  = "systemtmp"
    tags                         = local.tags
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.control_plane.id]
  }

  kubelet_identity {
    client_id                 = azurerm_user_assigned_identity.kubelet.client_id
    object_id                 = azurerm_user_assigned_identity.kubelet.principal_id
    user_assigned_identity_id = azurerm_user_assigned_identity.kubelet.id
  }

  node_provisioning_profile {
    mode = "Manual"
  }

  azure_active_directory_role_based_access_control {
    tenant_id          = var.tenant_id
    azure_rbac_enabled = true
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_data_plane  = "cilium"
    network_policy      = "cilium"
    pod_cidr            = var.pod_cidr
    service_cidr        = var.service_cidr
    dns_service_ip      = var.dns_service_ip
    load_balancer_sku   = "standard"
    outbound_type       = "loadBalancer"
  }

  tags = local.tags

  depends_on = [
    azurerm_role_assignment.aks_subnet_network_contributor,
    azurerm_role_assignment.control_plane_kubelet_identity_operator,
  ]

  timeouts {
    create = "45m"
    update = "45m"
    delete = "45m"
  }
}

resource "azurerm_role_assignment" "kubelet_acr_pull" {
  scope                            = azurerm_container_registry.lab.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_user_assigned_identity.kubelet.principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "operator_cluster_admin" {
  scope                = azurerm_kubernetes_cluster.lab.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = var.bootstrap_operator_object_id
  principal_type       = "User"
}
