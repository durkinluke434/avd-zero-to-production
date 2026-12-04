variable "subscription_id" {
  description = "Target Azure subscription ID"
  type        = string
}
variable "azuredevops_org_service_url" {
  description = "Azure DevOps organisation URL"
  type        = string
}
variable "subscription_name" {
  description = "Existing Azure subscription display name"
  type        = string
}
variable "location" {
  description = "Region for bootstrap identity resources"
  type        = string
  default     = "uksouth"
}
variable "azuredevops_project_id" {
  description = "Existing Azure DevOps project GUID"
  type        = string
}
variable "service_connection_name" {
  description = "ARM service connection used by the workload pipeline"
  type        = string
  default     = "sc-avd-lab-wif"
}
variable "bootstrap_resource_group_name" {
  description = "Resource group for the long-lived deployment identity"
  type        = string
  default     = "rg-avd-bootstrap-uks"
}
variable "managed_identity_name" {
  description = "User-assigned managed identity name"
  type        = string
  default     = "id-avd-ado-deploy-uks"
}
variable "federated_credential_name" {
  description = "Name of federated identity credential"
  type        = string
  default     = "fic-avd-ado-wif"
}
variable "state_storage_resource_group_name" {
  description = "Existing resource group holding workload Terraform state"
  type        = string
  default     = "rg-tfstate-lab-uks"
}
variable "state_storage_account_name" {
  description = "Existing Terraform state storage account"
  type        = string
}
variable "state_container_name" {
  description = "Existing blob container for workload state"
  type        = string
  default     = "tfstate"
}
variable "grant_subscription_contributor" {
  description = "Grant the deployment identity subscription Contributor (lab-only broad scope)"
  type        = bool
  default     = true
}
variable "grant_subscription_rbac_admin" {
  description = "Grant subscription Role Based Access Control Administrator; required if workload Terraform creates RBAC at resource-group creation time"
  type        = bool
  default     = true
}
variable "key_vault_name" {
  description = "Optional pre-existing Key Vault name (empty disables Key Vault role assignment)"
  type        = string
  default     = ""
}
variable "key_vault_resource_group_name" {
  description = "Resource group for optional pre-existing Key Vault"
  type        = string
  default     = "rg-avd-secrets-uks"
}
variable "create_variable_group" {
  description = "Create vg-avd-lab in the existing Azure DevOps project"
  type        = bool
  default     = true
}
variable "avd_user_group_object_id" {
  description = "Existing Entra group object ID used in workload RBAC"
  type        = string
}
variable "create_ado_environment" {
  description = "Create avd-lab environment; approval CHECK must be configured separately"
  type        = bool
  default     = true
}
