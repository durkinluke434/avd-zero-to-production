# ============================================================
# Azure Virtual Desktop lab - networking
# ============================================================
# Private session hosts, no inbound RDP, outbound via NAT Gateway.

resource "azurerm_resource_group" "avd" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "avd" {
  name                = var.vnet_name
  location            = azurerm_resource_group.avd.location
  resource_group_name = azurerm_resource_group.avd.name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "avd" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.avd.name
  virtual_network_name = azurerm_virtual_network.avd.name
  address_prefixes     = var.subnet_address_prefixes
}

resource "azurerm_network_security_group" "avd" {
  name                = var.nsg_name
  location            = azurerm_resource_group.avd.location
  resource_group_name = azurerm_resource_group.avd.name

  # No custom inbound rules. AVD uses reverse connect, so session hosts
  # never need public inbound RDP (3389). Azure's default NSG rules apply.
}

resource "azurerm_subnet_network_security_group_association" "avd" {
  subnet_id                 = azurerm_subnet.avd.id
  network_security_group_id = azurerm_network_security_group.avd.id
}

# Outbound internet access for the session hosts (AVD agent, Windows
# Update, Microsoft 365). This is egress only - nothing inbound.

resource "azurerm_public_ip" "avd_nat" {
  name                = var.nat_public_ip_name
  location            = azurerm_resource_group.avd.location
  resource_group_name = azurerm_resource_group.avd.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_nat_gateway" "avd" {
  name                = var.nat_gateway_name
  location            = azurerm_resource_group.avd.location
  resource_group_name = azurerm_resource_group.avd.name
  sku_name            = "Standard"
}

resource "azurerm_nat_gateway_public_ip_association" "avd" {
  nat_gateway_id       = azurerm_nat_gateway.avd.id
  public_ip_address_id = azurerm_public_ip.avd_nat.id
}

resource "azurerm_subnet_nat_gateway_association" "avd" {
  subnet_id      = azurerm_subnet.avd.id
  nat_gateway_id = azurerm_nat_gateway.avd.id
}
