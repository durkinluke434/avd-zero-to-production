# Section 4: Azure Files share for FSLogix profiles, with Microsoft Entra Kerberos authentication.
#
# One manual step after the first apply: in Entra ID > App registrations > All applications,
# open "[Storage Account] <name>.file.core.windows.net" > API permissions > Grant admin consent.

resource "azurerm_storage_account" "fslogix" {
  name                            = "st${var.prefix}${random_string.suffix.result}"
  location                        = azurerm_resource_group.this.location
  resource_group_name             = azurerm_resource_group.this.name
  account_kind                    = "StorageV2"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  https_traffic_only_enabled      = true

  azure_files_authentication {
    directory_type = "AADKERB"
  }

  tags = var.tags
}

resource "azurerm_storage_share" "profiles" {
  name               = "profiles"
  storage_account_id = azurerm_storage_account.fslogix.id
  quota              = var.profile_share_quota_gb
  access_tier        = "TransactionOptimized"
}
