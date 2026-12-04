# ============================================================
# Azure Virtual Desktop lab - host pool, app group, workspace
# ============================================================

resource "azurerm_virtual_desktop_host_pool" "avd" {
  name                = var.host_pool_name
  location            = azurerm_resource_group.avd.location
  resource_group_name = azurerm_resource_group.avd.name

  type                     = "Pooled"
  load_balancer_type       = "BreadthFirst"
  maximum_sessions_allowed = var.max_sessions_per_host
  validate_environment     = true

  # Microsoft Entra single sign-on. This replaces the older
  # targetisaadjoined:i:1 property. SSO also needs the one-time tenant
  # setting in scripts/02-enable-entra-sso.ps1.
  custom_rdp_properties = "enablerdsaadauth:i:1;"

  friendly_name = "AVD Lab Host Pool"
  description   = "AVD host pool deployed using Terraform"
}

# Registration tokens expire. time_rotating sets the expiry and is
# replaced when it passes, which produces a fresh token on the next apply.
resource "time_rotating" "avd_registration" {
  rotation_hours = var.registration_token_rotation_hours
}

resource "azurerm_virtual_desktop_host_pool_registration_info" "avd" {
  hostpool_id     = azurerm_virtual_desktop_host_pool.avd.id
  expiration_date = time_rotating.avd_registration.rotation_rfc3339
}

resource "azurerm_virtual_desktop_application_group" "desktop" {
  name                = var.desktop_app_group_name
  location            = azurerm_resource_group.avd.location
  resource_group_name = azurerm_resource_group.avd.name

  type         = "Desktop"
  host_pool_id = azurerm_virtual_desktop_host_pool.avd.id

  friendly_name = "AVD Lab Desktop"
  description   = "Desktop application group for the AVD lab"
}

resource "azurerm_virtual_desktop_workspace" "avd" {
  name                = var.workspace_name
  location            = azurerm_resource_group.avd.location
  resource_group_name = azurerm_resource_group.avd.name

  friendly_name = "AVD Lab Workspace"
  description   = "Workspace for the Terraform AVD lab"
}

resource "azurerm_virtual_desktop_workspace_application_group_association" "desktop" {
  workspace_id         = azurerm_virtual_desktop_workspace.avd.id
  application_group_id = azurerm_virtual_desktop_application_group.desktop.id
}
