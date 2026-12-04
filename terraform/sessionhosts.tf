# ============================================================
# Azure Virtual Desktop lab - session hosts
# ============================================================

# ------------------------------------------------------------
# 1. Existing Key Vault (Azure RBAC permission model)
# ------------------------------------------------------------
# Created beforehand by scripts/01-prerequisites.ps1 in its own
# resource group. The pipeline identity needs Key Vault Secrets
# Officer on it (granted by the bootstrap). Contributor alone does
# NOT give access to secrets.

data "azurerm_key_vault" "avd" {
  name                = var.key_vault_name
  resource_group_name = var.key_vault_resource_group_name
}

# ------------------------------------------------------------
# 2. Local administrator password
# ------------------------------------------------------------
# Never supplied through tfvars. It is still stored in Terraform
# state and in the saved plan, so protect both.

resource "random_password" "avd_admin" {
  length  = var.admin_password_length
  special = true
}

resource "azurerm_key_vault_secret" "avd_admin" {
  name         = var.admin_password_secret_name
  value        = random_password.avd_admin.result
  key_vault_id = data.azurerm_key_vault.avd.id
}

# ------------------------------------------------------------
# 3. Private NICs (no public IP)
# ------------------------------------------------------------

resource "azurerm_network_interface" "avd" {
  count = var.vm_count

  name                = format("%s-nic-%02d", var.prefix, count.index + 1)
  location            = azurerm_resource_group.avd.location
  resource_group_name = azurerm_resource_group.avd.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.avd.id
    private_ip_address_allocation = "Dynamic"
  }
}

# ------------------------------------------------------------
# 4. Windows 11 Enterprise multi-session VMs
# ------------------------------------------------------------

resource "azurerm_windows_virtual_machine" "avd" {
  count = var.vm_count

  name                = format("%s-sh-%02d", var.prefix, count.index + 1)
  resource_group_name = azurerm_resource_group.avd.name
  location            = azurerm_resource_group.avd.location
  size                = var.vm_size
  license_type        = var.session_host_license_type

  admin_username = var.admin_username
  admin_password = random_password.avd_admin.result

  network_interface_ids = [
    azurerm_network_interface.avd[count.index].id
  ]

  # Required for Microsoft Entra join
  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = var.os_disk_caching
    storage_account_type = var.os_disk_storage_account_type
  }

  source_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = var.image_version
  }
}

# ------------------------------------------------------------
# 5. Microsoft Entra join
# ------------------------------------------------------------
# mdmId must be present. An empty string means "don't enrol in
# Intune". Use "0000000a-0000-0000-c000-000000000000" to enrol.

resource "azurerm_virtual_machine_extension" "entra_join" {
  count = var.vm_count

  name                       = "AADLoginForWindows"
  virtual_machine_id         = azurerm_windows_virtual_machine.avd[count.index].id
  publisher                  = "Microsoft.Azure.ActiveDirectory"
  type                       = "AADLoginForWindows"
  type_handler_version       = var.aad_login_extension_version
  auto_upgrade_minor_version = true

  settings = jsonencode({
    mdmId = ""
  })
}

# ------------------------------------------------------------
# 6. AVD agent install and host pool registration (DSC)
# ------------------------------------------------------------
# UseAgentDownloadEndpoint must be a JSON Boolean (true), not the
# string "true" - the string breaks the DSC parameter conversion.
#
# Note: Microsoft is retiring the DSC VM extension on 31 March 2028.

resource "azurerm_virtual_machine_extension" "avd_registration" {
  count = var.vm_count

  name                       = format("%s-avd-dsc-%02d", var.prefix, count.index + 1)
  virtual_machine_id         = azurerm_windows_virtual_machine.avd[count.index].id
  publisher                  = "Microsoft.Powershell"
  type                       = "DSC"
  type_handler_version       = var.dsc_extension_version
  auto_upgrade_minor_version = true

  settings = jsonencode({
    modulesUrl            = var.avd_dsc_configuration_url
    configurationFunction = "Configuration.ps1\\AddSessionHost"

    properties = {
      HostPoolName             = azurerm_virtual_desktop_host_pool.avd.name
      UseAgentDownloadEndpoint = true
    }
  })

  protected_settings = jsonencode({
    properties = {
      registrationInfoToken = azurerm_virtual_desktop_host_pool_registration_info.avd.token
    }
  })

  # The token only matters at first registration. Without this, every
  # token rotation would re-run DSC on hosts that are already registered.
  lifecycle {
    ignore_changes = [protected_settings]
  }

  depends_on = [
    azurerm_virtual_machine_extension.entra_join
  ]
}
