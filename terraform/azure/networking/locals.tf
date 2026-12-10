locals {
  tags = {
    project     = var.name_prefix
    environment = "lab"
    managed-by  = "terraform"
    repository  = var.github_repository
    cost-centre = "learning"
    owner       = var.owner
    phase       = "networking"
  }
}
