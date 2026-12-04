# The workload Terraform creates rg-avd-lab-uks and assigns user roles in
# the same run, so this LAB grants Contributor and Role Based Access
# Control Administrator at subscription scope.
#
# Do not copy this into production. There: pre-create the workload
# resource group, scope both roles to it, and add a condition to the RBAC
# Administrator assignment that limits which roles the pipeline can assign.

resource "azurerm_role_assignment" "contributor" {
  count                = var.grant_subscription_contributor ? 1 : 0
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.pipeline.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "rbac_admin" {
  count                = var.grant_subscription_rbac_admin ? 1 : 0
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azurerm_user_assigned_identity.pipeline.principal_id
  principal_type       = "ServicePrincipal"
}

# Existing state resources; bootstrap must NOT recreate them.
data "azurerm_storage_account" "state" {
  name                = var.state_storage_account_name
  resource_group_name = var.state_storage_resource_group_name
}

resource "azurerm_role_assignment" "state_blob" {
  scope                = data.azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.pipeline.principal_id
  principal_type       = "ServicePrincipal"
}

# Key Vault data-plane access for azurerm_key_vault_secret.
# Contributor does NOT grant this. Set key_vault_name in terraform.tfvars,
# otherwise this role is skipped and the workload gets a 403 on the secret.
data "azurerm_key_vault" "existing" {
  count               = var.key_vault_name != "" ? 1 : 0
  name                = var.key_vault_name
  resource_group_name = var.key_vault_resource_group_name
}

resource "azurerm_role_assignment" "key_vault_secret_officer" {
  count                = var.key_vault_name != "" ? 1 : 0
  scope                = data.azurerm_key_vault.existing[0].id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = azurerm_user_assigned_identity.pipeline.principal_id
  principal_type       = "ServicePrincipal"
}
