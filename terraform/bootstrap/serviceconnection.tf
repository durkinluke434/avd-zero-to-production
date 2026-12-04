# Existing Azure DevOps project is referenced by its ID.
# The connection itself is provisioned by Terraform.
resource "azuredevops_serviceendpoint_azurerm" "avd" {
  project_id                             = var.azuredevops_project_id
  service_endpoint_name                  = var.service_connection_name
  description                            = "AVD Terraform deployment using workload identity federation; managed by bootstrap Terraform"
  service_endpoint_authentication_scheme = "WorkloadIdentityFederation"

  credentials {
    serviceprincipalid = azurerm_user_assigned_identity.pipeline.client_id
  }

  azurerm_spn_tenantid      = azurerm_user_assigned_identity.pipeline.tenant_id
  azurerm_subscription_id   = var.subscription_id
  azurerm_subscription_name = var.subscription_name
}
