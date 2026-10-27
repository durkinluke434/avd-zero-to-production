# Section 3: session hosts - Windows 11 multi-session, Entra ID joined, registered to the host pool.

resource "random_password" "admin" {
  length           = 24
  special          = true
  override_special = "!@#%*()-_=+"
  min_lower        = 2
  min_upper        = 2
  min_numeric      = 2
  min_special      = 2
}

resource "azurerm_network_interface" "session_host" {
  count = var.session_host_count

  name                = format("nic-%s-%02d", local.name, count.index + 1)
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.session_hosts.id
    private_ip_address_allocation = "Dynamic"
    # No public IP - never put one on a session host.
  }
}

resource "azurerm_windows_virtual_machine" "session_host" {
  count = var.session_host_count

  name                  = format("vm-%s-%02d", local.name, count.index + 1)
  computer_name         = format("%s-sh%02d", var.prefix, count.index + 1) # 15-character NetBIOS limit
  location              = azurerm_resource_group.this.location
  resource_group_name   = azurerm_resource_group.this.name
  size                  = var.vm_size
  admin_username        = var.admin_username
  admin_password        = random_password.admin.result
  network_interface_ids = [azurerm_network_interface.session_host[count.index].id]

  license_type = "Windows_Client" # uses users' Windows Enterprise rights

  # Trusted Launch (section 7)
  secure_boot_enabled = true
  vtpm_enabled        = true

  os_disk {
    name                 = format("osdisk-%s-%02d", local.name, count.index + 1)
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = var.image.publisher
    offer     = var.image.offer
    sku       = var.image.sku
    version   = var.image.version
  }

  identity {
    type = "SystemAssigned" # required for Entra ID join
  }

  tags = var.tags
}

# Join the VM to Microsoft Entra ID.
resource "azurerm_virtual_machine_extension" "entra_join" {
  count = var.session_host_count

  name                       = "AADLoginForWindows"
  virtual_machine_id         = azurerm_windows_virtual_machine.session_host[count.index].id
  publisher                  = "Microsoft.Azure.ActiveDirectory"
  type                       = "AADLoginForWindows"
  type_handler_version       = "2.0"
  auto_upgrade_minor_version = true

  settings = var.intune_enroll ? jsonencode({
    mdmId = "0000000a-0000-0000-c000-000000000000" # Intune
  }) : null

  tags = var.tags
}

# Install the AVD agent and register the host with the host pool.
resource "azurerm_virtual_machine_extension" "avd_agent" {
  count = var.session_host_count

  name                       = "Microsoft.PowerShell.DSC"
  virtual_machine_id         = azurerm_windows_virtual_machine.session_host[count.index].id
  publisher                  = "Microsoft.Powershell"
  type                       = "DSC"
  type_handler_version       = "2.73"
  auto_upgrade_minor_version = true

  settings = jsonencode({
    modulesUrl            = var.avd_agent_dsc_url
    configurationFunction = "Configuration.ps1\\AddSessionHost"
    properties = {
      HostPoolName = azurerm_virtual_desktop_host_pool.this.name
      aadJoin      = true
    }
  })

  protected_settings = jsonencode({
    properties = {
      registrationInfoToken = azurerm_virtual_desktop_host_pool_registration_info.this.token
    }
  })

  # The token rotates every 25 days; don't rerun registration on hosts that are already in the pool.
  lifecycle {
    ignore_changes = [settings, protected_settings]
  }

  depends_on = [azurerm_virtual_machine_extension.entra_join]

  tags = var.tags
}

# Section 4: configure FSLogix Profile Containers on each host.
resource "azurerm_virtual_machine_run_command" "fslogix" {
  count = var.configure_fslogix ? var.session_host_count : 0

  name               = "ConfigureFSLogix"
  location           = azurerm_resource_group.this.location
  virtual_machine_id = azurerm_windows_virtual_machine.session_host[count.index].id

  source {
    script = file("${path.module}/../scripts/Set-FSLogixProfile.ps1")
  }

  parameter {
    name  = "StorageAccountName"
    value = azurerm_storage_account.fslogix.name
  }

  parameter {
    name  = "ShareName"
    value = azurerm_storage_share.profiles.name
  }

  depends_on = [azurerm_virtual_machine_extension.avd_agent]

  tags = var.tags
}
