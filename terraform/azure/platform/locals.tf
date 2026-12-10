locals {
  aks_name = "aks-${var.name_prefix}-${var.location}"

  tags = {
    project     = var.name_prefix
    environment = "lab"
    managed-by  = "terraform"
    repository  = var.github_repository
    cost-centre = "learning"
    owner       = var.owner
    phase       = "platform"
  }
}
