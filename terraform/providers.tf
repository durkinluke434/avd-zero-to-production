# ============================================================
# Azure Virtual Desktop lab - provider configuration
# ============================================================

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.81"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }

    time = {
      source  = "hashicorp/time"
      version = "~> 0.14"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = var.subscription_id

  # Authentication:
  # - Locally: your Azure CLI sign-in (az login).
  # - In Azure DevOps: workload identity federation. The pipeline sets
  #   ARM_USE_OIDC, ARM_CLIENT_ID, ARM_TENANT_ID and related variables.
}
