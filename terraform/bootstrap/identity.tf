# Bootstrap identity survives workload destroy.
resource "azurerm_resource_group" "bootstrap" {
  name     = var.bootstrap_resource_group_name
  location = var.location
}

resource "azurerm_user_assigned_identity" "pipeline" {
  name                = var.managed_identity_name
  location            = azurerm_resource_group.bootstrap.location
  resource_group_name = azurerm_resource_group.bootstrap.name
}
