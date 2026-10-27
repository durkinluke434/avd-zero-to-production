# Section 3: host pool, desktop application group and workspace.

resource "azurerm_virtual_desktop_host_pool" "this" {
  name                     = "hp-${local.name}-pooled"
  location                 = azurerm_resource_group.this.location
  resource_group_name      = azurerm_resource_group.this.name
  friendly_name            = "AVD Lab pooled desktops"
  type                     = "Pooled"
  load_balancer_type       = "BreadthFirst"
  maximum_sessions_allowed = var.max_sessions_per_host
  preferred_app_group_type = "Desktop"
  start_vm_on_connect      = true
  validate_environment     = false

  # Entra ID-joined hosts + SSO (section 3), then sensible redirection defaults (section 8).
  custom_rdp_properties = join("", [
    "targetisaadjoined:i:1;",
    "enablerdsaadauth:i:1;",
    "redirectclipboard:i:1;",
    "drivestoredirect:s:;",
    "redirectprinters:i:1;",
    "camerastoredirect:s:*;",
    "use multimon:i:1;",
  ])

  tags = var.tags
}

# Registration tokens last at most 30 days. time_rotating renews it before then;
# the session host extension ignores the change, so existing hosts are untouched.
resource "time_rotating" "registration" {
  rotation_days = 25
}

resource "azurerm_virtual_desktop_host_pool_registration_info" "this" {
  hostpool_id     = azurerm_virtual_desktop_host_pool.this.id
  expiration_date = time_rotating.registration.rotation_rfc3339
}

resource "azurerm_virtual_desktop_application_group" "desktop" {
  name                = "dag-${local.name}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  type                = "Desktop"
  host_pool_id        = azurerm_virtual_desktop_host_pool.this.id
  friendly_name       = "Desktop"
  tags                = var.tags
}

resource "azurerm_virtual_desktop_workspace" "this" {
  name                = "ws-${local.name}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  friendly_name       = "AVD Lab"
  tags                = var.tags
}

resource "azurerm_virtual_desktop_workspace_application_group_association" "desktop" {
  workspace_id         = azurerm_virtual_desktop_workspace.this.id
  application_group_id = azurerm_virtual_desktop_application_group.desktop.id
}
