# Role assignments for users and for the Azure Virtual Desktop service principal.

# The first-party "Azure Virtual Desktop" app (same ID in every tenant).
data "azuread_service_principal" "avd" {
  client_id = "9cdead84-a844-4324-93f2-b2e6bb768d07"
}

# ---------- Users (sections 2, 3, 4) ----------

# See the desktop in the client.
resource "azurerm_role_assignment" "users_desktop" {
  scope                = azurerm_virtual_desktop_application_group.desktop.id
  role_definition_name = "Desktop Virtualization User"
  principal_id         = var.avd_users_group_object_id
}

# Sign in to Entra ID-joined session hosts.
resource "azurerm_role_assignment" "users_vm_login" {
  scope                = azurerm_resource_group.this.id
  role_definition_name = "Virtual Machine User Login"
  principal_id         = var.avd_users_group_object_id
}

# Read and write their own FSLogix profile.
resource "azurerm_role_assignment" "users_profiles" {
  scope                = azurerm_storage_account.fslogix.id
  role_definition_name = "Storage File Data SMB Share Contributor"
  principal_id         = var.avd_users_group_object_id
}

# Whoever runs Terraform can manage profile folders (NTFS permissions, cleanup).
resource "azurerm_role_assignment" "deployer_profiles_admin" {
  scope                = azurerm_storage_account.fslogix.id
  role_definition_name = "Storage File Data SMB Share Elevated Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

# ---------- AVD service principal (sections 3 and 9) ----------

# Lets AVD start VMs on connect and start/stop them for the scaling plan.
resource "azurerm_role_assignment" "avd_power_on_off" {
  scope                = azurerm_resource_group.this.id
  role_definition_name = "Desktop Virtualization Power On Off Contributor"
  principal_id         = data.azuread_service_principal.avd.object_id
}
