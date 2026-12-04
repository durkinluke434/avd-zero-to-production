# ============================================================
# Azure Virtual Desktop lab - outputs
# ============================================================
# Never output the admin password, registration token or secret values.

output "resource_group_name" {
  value = azurerm_resource_group.avd.name
}

output "host_pool_name" {
  value = azurerm_virtual_desktop_host_pool.avd.name
}

output "host_pool_id" {
  value = azurerm_virtual_desktop_host_pool.avd.id
}

output "workspace_name" {
  value = azurerm_virtual_desktop_workspace.avd.name
}

output "desktop_app_group_name" {
  value = azurerm_virtual_desktop_application_group.desktop.name
}

output "session_host_names" {
  value = azurerm_windows_virtual_machine.avd[*].name
}

output "session_host_private_ips" {
  value = azurerm_network_interface.avd[*].private_ip_address
}

output "vnet_name" {
  value = azurerm_virtual_network.avd.name
}

output "admin_password_secret_name" {
  description = "Key Vault secret holding the local admin password (read it from Key Vault, not from Terraform)"
  value       = azurerm_key_vault_secret.avd_admin.name
}
