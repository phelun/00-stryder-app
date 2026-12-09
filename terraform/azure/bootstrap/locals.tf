locals {
  state_resource_group_name = "rg-${var.name_prefix}-tfstate-${var.location}"
  lab_resource_group_name   = "rg-${var.name_prefix}-lab-${var.location}"
  plan_identity_name        = "id-${var.name_prefix}-github-plan-${var.location}"
  apply_identity_name       = "id-${var.name_prefix}-github-${var.location}"

  tags = {
    project     = var.name_prefix
    environment = "lab"
    managed-by  = "terraform"
    repository  = var.github_repository
    cost-centre = "learning"
    owner       = var.owner
  }
}
