resource "azurerm_public_ip" "firewall" {
  name                = "pip-banking-firewall"
  location            = azurerm_resource_group.banking.location
  resource_group_name = azurerm_resource_group.banking.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_firewall" "banking" {
  name                = "fw-banking"
  location            = azurerm_resource_group.banking.location
  resource_group_name = azurerm_resource_group.banking.name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }
}

resource "azurerm_firewall_network_rule_collection" "banking" {
  name                = "banking-network-rules"
  azure_firewall_name = azurerm_firewall.banking.name
  resource_group_name = azurerm_resource_group.banking.name
  priority            = 100
  action              = "Allow"

  rule {
    name                  = "AllowWebTraffic"
    source_addresses      = ["10.20.2.0/24", "10.20.3.0/24"]
    destination_addresses = ["*"]
    destination_ports     = ["80", "443"]
    protocols             = ["TCP"]
  }

  rule {
    name                  = "AllowSQL"
    source_addresses      = ["10.20.3.0/24"]
    destination_addresses = ["Sql"]
    destination_ports     = ["1433"]
    protocols             = ["TCP"]
  }
}