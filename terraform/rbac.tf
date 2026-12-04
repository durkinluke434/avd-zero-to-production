# ============================================================
# Azure Virtual Desktop lab - user access
# ============================================================
# Two different jobs:
# - Desktop Virtualization User: which AVD resources users can see.
# - Virtual Machine User Login: lets users sign in to Entra-joined VMs.

resource "azurerm_role_assignment" "avd_desktop_user" {
  scope                = azurerm_virtual_desktop_application_group.desktop.id
  role_definition_name = "Desktop Virtualization User"
  principal_id         = var.avd_user_group_object_id
  principal_type       = "Group"
}

resource "azurerm_role_assignment" "avd_vm_login" {
  scope                = azurerm_resource_group.avd.id
  role_definition_name = "Virtual Machine User Login"
  principal_id         = var.avd_user_group_object_id
  principal_type       = "Group"
}
