moved {
  from = azurerm_user_assigned_identity.github
  to   = azurerm_user_assigned_identity.apply
}

moved {
  from = azurerm_role_assignment.subscription_reader
  to   = azurerm_role_assignment.apply_subscription_reader
}

moved {
  from = azurerm_role_assignment.state_blob_contributor
  to   = azurerm_role_assignment.apply_state_blob_contributor
}
