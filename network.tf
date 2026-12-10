resource "azurerm_virtual_network" "banking" {
  name                = "vnet-banking"
  location            = azurerm_resource_group.banking.location
  resource_group_name = azurerm_resource_group.banking.name
  address_space       = ["10.20.0.0/16"]
}
resource "azurerm_subnet" "dmz" {
  name                 = "snet-dmz"
  resource_group_name  = azurerm_resource_group.banking.name
  virtual_network_name = azurerm_virtual_network.banking.name
  address_prefixes     = ["10.20.1.0/24"]
}

resource "azurerm_subnet" "web" {
  name                 = "snet-web"
  resource_group_name  = azurerm_resource_group.banking.name
  virtual_network_name = azurerm_virtual_network.banking.name
  address_prefixes     = ["10.20.2.0/24"]
}

resource "azurerm_subnet" "business" {
  name                 = "snet-business"
  resource_group_name  = azurerm_resource_group.banking.name
  virtual_network_name = azurerm_virtual_network.banking.name
  address_prefixes     = ["10.20.3.0/24"]
}

resource "azurerm_subnet" "data" {
  name                 = "snet-data"
  resource_group_name  = azurerm_resource_group.banking.name
  virtual_network_name = azurerm_virtual_network.banking.name
  address_prefixes     = ["10.20.4.0/24"]
}

resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.banking.name
  virtual_network_name = azurerm_virtual_network.banking.name
  address_prefixes     = ["10.20.5.0/26"]
}

resource "azurerm_subnet" "firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.banking.name
  virtual_network_name = azurerm_virtual_network.banking.name
  address_prefixes     = ["10.20.6.0/26"]
}