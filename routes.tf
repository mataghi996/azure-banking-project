resource "azurerm_route_table" "banking" {
  name                = "rt-banking"
  location            = azurerm_resource_group.banking.location
  resource_group_name = azurerm_resource_group.banking.name

  route {
    name                   = "route-to-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.banking.ip_configuration[0].private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "business" {
  subnet_id      = azurerm_subnet.business.id
  route_table_id = azurerm_route_table.banking.id
}