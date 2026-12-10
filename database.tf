resource "azurerm_mssql_server" "primary" {
  name                         = "${var.sql_name_prefix}-primary"
  resource_group_name          = azurerm_resource_group.banking.name
  location                     = azurerm_resource_group.banking.location
  version                      = "12.0"
  administrator_login          = "sqladmin"
  administrator_login_password = var.sql_password
  connection_policy            = "Proxy"
}
resource "azurerm_mssql_server" "secondary" {
  name                         = "${var.sql_name_prefix}-secondary"
  resource_group_name          = azurerm_resource_group.banking.name
  location                     = "Canada East"
  version                      = "12.0"
  administrator_login          = "sqladmin"
  administrator_login_password = var.sql_password
}
resource "azurerm_mssql_database" "banking" {
  name      = "BankingDB"
  server_id = azurerm_mssql_server.primary.id
  sku_name  = "S0"
}
resource "azurerm_mssql_failover_group" "banking" {
  name      = "${var.sql_name_prefix}-failover"
  server_id = azurerm_mssql_server.primary.id
  databases = [azurerm_mssql_database.banking.id]

  partner_server {
    id = azurerm_mssql_server.secondary.id
  }

  read_write_endpoint_failover_policy {
    mode          = "Automatic"
    grace_minutes = 60
  }
}
resource "azurerm_mssql_firewall_rule" "primary" {
  name             = "AllowAzureFirewall"
  server_id        = azurerm_mssql_server.primary.id
  start_ip_address = azurerm_public_ip.firewall.ip_address
  end_ip_address   = azurerm_public_ip.firewall.ip_address
}

resource "azurerm_mssql_firewall_rule" "secondary" {
  name             = "AllowAzureFirewall"
  server_id        = azurerm_mssql_server.secondary.id
  start_ip_address = azurerm_public_ip.firewall.ip_address
  end_ip_address   = azurerm_public_ip.firewall.ip_address
}