# Azure DevOps objects the workload pipeline expects.
# If these objects already exist, set both toggles false or import them.
resource "azuredevops_variable_group" "avd" {
  count        = var.create_variable_group ? 1 : 0
  project_id   = var.azuredevops_project_id
  name         = "vg-avd-lab"
  description  = "Non-secret values used by the AVD workload pipeline"
  allow_access = false # Explicitly authorise the intended pipeline.

  variable {
    name  = "azureServiceConnection"
    value = var.service_connection_name
  }
  variable {
    name  = "subscriptionId"
    value = var.subscription_id
  }
  variable {
    name  = "avdUserGroupObjectId"
    value = var.avd_user_group_object_id
  }
}

resource "azuredevops_environment" "avd" {
  count       = var.create_ado_environment ? 1 : 0
  project_id  = var.azuredevops_project_id
  name        = "avd-lab"
  description = "AVD workload deployment environment; configure manual approval in ADO"
}

# Two manual steps in Azure DevOps after the bootstrap runs:
# 1. Pipelines > Environments > avd-lab > Approvals and checks: add an
#    Approvals check. Creating the environment does NOT create a gate.
# 2. Authorise ONLY the AVD pipeline to use the service connection and
#    variable group (on the first run, or under Pipeline permissions).
