output "service_connection_name" {
  value       = azuredevops_serviceendpoint_azurerm.avd.service_endpoint_name
  description = "Name to use in AzureCLI@2 azureSubscription"
}
output "service_connection_id" {
  value       = azuredevops_serviceendpoint_azurerm.avd.id
  description = "Azure DevOps service endpoint ID"
}
output "managed_identity_client_id" {
  value = azurerm_user_assigned_identity.pipeline.client_id
}
output "managed_identity_principal_id" {
  value = azurerm_user_assigned_identity.pipeline.principal_id
}
output "federation_issuer" {
  value = azuredevops_serviceendpoint_azurerm.avd.workload_identity_federation_issuer
}
output "federation_subject" {
  value = azuredevops_serviceendpoint_azurerm.avd.workload_identity_federation_subject
}
output "variable_group_name" {
  value = var.create_variable_group ? azuredevops_variable_group.avd[0].name : "Not created by bootstrap"
}
output "environment_name" {
  value = var.create_ado_environment ? azuredevops_environment.avd[0].name : "Not created by bootstrap"
}
