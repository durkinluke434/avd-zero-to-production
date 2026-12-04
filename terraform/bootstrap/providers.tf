terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.81"
    }
    azuredevops = {
      source  = "microsoft/azuredevops"
      version = "~> 1.16"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# The Azure DevOps provider authenticates with AZDO_PERSONAL_ACCESS_TOKEN
# set in your own shell for the duration of the bootstrap run.
# Never put the PAT in tfvars or commit it.
provider "azuredevops" {
  org_service_url = var.azuredevops_org_service_url
}
