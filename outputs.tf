output "resource_group_name" {
  value = azurerm_resource_group.banking.name
}

output "virtual_network_name" {
  value = azurerm_virtual_network.banking.name
}

output "frontend_public_ip" {
  value = azurerm_public_ip.frontend.ip_address
}

output "backend_private_ip" {
  value = azurerm_lb.backend.private_ip_address
}

output "firewall_public_ip" {
  value = azurerm_public_ip.firewall.ip_address
}

output "web_scale_set" {
  value = azurerm_linux_virtual_machine_scale_set.web.name
}

output "business_scale_set" {
  value = azurerm_linux_virtual_machine_scale_set.business.name
}

output "primary_sql_server" {
  value = azurerm_mssql_server.primary.fully_qualified_domain_name
}

output "secondary_sql_server" {
  value = azurerm_mssql_server.secondary.fully_qualified_domain_name
}

output "sql_failover_endpoint" {
  value = "${azurerm_mssql_failover_group.banking.name}.database.windows.net"
}

output "domain_name" {
  value = azurerm_dns_zone.banking.name
}