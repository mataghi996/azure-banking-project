
resource "azurerm_dns_zone" "banking" {
  name                = "banking.example.com"
  resource_group_name = azurerm_resource_group.banking.name
}

resource "azurerm_dns_a_record" "banking" {
  name                = "@"
  zone_name           = azurerm_dns_zone.banking.name
  resource_group_name = azurerm_resource_group.banking.name
  ttl                 = 300
  records             = [azurerm_public_ip.frontend.ip_address]
}