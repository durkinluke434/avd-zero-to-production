# ============================================================
# Azure Virtual Desktop lab - remote state
# ============================================================
# The state storage account is created BEFORE this configuration
# (see scripts/01-prerequisites.ps1) so that destroying the lab
# never touches its own state.
#
# Backend blocks cannot use variables: replace the storage account
# name below with the one you created. Storage account names are
# globally unique.

terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-lab-uks"
    storage_account_name = "REPLACE-with-your-state-storage-account"
    container_name       = "tfstate"
    key                  = "avd-lab.tfstate"

    # Microsoft Entra ID authentication to Blob Storage (no access keys)
    use_azuread_auth = true

    # Workload identity federation (OIDC) when running in Azure DevOps
    use_oidc = true
  }
}
