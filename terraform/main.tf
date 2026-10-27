locals {
  # e.g. avdlab-uks
  region_short = {
    uksouth     = "uks"
    ukwest      = "ukw"
    northeurope = "neu"
    westeurope  = "weu"
    eastus      = "eus"
    eastus2     = "eus2"
  }
  name = "${var.prefix}-${lookup(local.region_short, var.location, var.location)}"
}

resource "random_string" "suffix" {
  length  = 6
  lower   = true
  upper   = false
  numeric = true
  special = false
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name}"
  location = var.location
  tags     = var.tags
}

data "azurerm_client_config" "current" {}
