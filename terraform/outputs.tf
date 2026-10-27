output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "host_pool_name" {
  value = azurerm_virtual_desktop_host_pool.this.name
}

output "workspace_name" {
  value = azurerm_virtual_desktop_workspace.this.name
}

output "session_host_names" {
  value = azurerm_windows_virtual_machine.session_host[*].name
}

output "fslogix_storage_account" {
  description = "Grant admin consent to this storage account's Entra Kerberos app registration after the first apply."
  value       = azurerm_storage_account.fslogix.name
}

output "fslogix_profile_path" {
  value = "\\\\${azurerm_storage_account.fslogix.name}.file.core.windows.net\\${azurerm_storage_share.profiles.name}"
}

output "admin_username" {
  value = var.admin_username
}

output "admin_password" {
  description = "Local admin password. Read it with: terraform output -raw admin_password"
  value       = random_password.admin.result
  sensitive   = true
}
