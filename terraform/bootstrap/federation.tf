# Do not hard-code issuer or subject. Azure DevOps supplies the actual
# values for the service connection, including newer Microsoft Entra issuers.
resource "azurerm_federated_identity_credential" "pipeline" {
  name                      = var.federated_credential_name
  user_assigned_identity_id = azurerm_user_assigned_identity.pipeline.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = azuredevops_serviceendpoint_azurerm.avd.workload_identity_federation_issuer
  subject                   = azuredevops_serviceendpoint_azurerm.avd.workload_identity_federation_subject
}
