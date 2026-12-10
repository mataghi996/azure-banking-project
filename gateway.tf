resource "azurerm_lb" "gateway" {
  name                = "lb-banking-gateway"
  location            = azurerm_resource_group.banking.location
  resource_group_name = azurerm_resource_group.banking.name
  sku                 = "Gateway"

  frontend_ip_configuration {
    name                          = "gateway-ip"
    subnet_id                     = azurerm_subnet.dmz.id
    private_ip_address_allocation = "Dynamic"
  }
}
resource "azurerm_lb_backend_address_pool" "nva" {
  name            = "nva-backend-pool"
  loadbalancer_id = azurerm_lb.gateway.id

  tunnel_interface {
    identifier = 900
    type       = "Internal"
    protocol   = "VXLAN"
    port       = 10800
  }

  tunnel_interface {
    identifier = 901
    type       = "External"
    protocol   = "VXLAN"
    port       = 10801
  }
}
resource "azurerm_lb_probe" "gateway" {
  name            = "gateway-health-probe"
  loadbalancer_id = azurerm_lb.gateway.id
  protocol        = "Tcp"
  port            = 80
}
resource "azurerm_lb_rule" "gateway" {
  name                           = "gateway-rule"
  loadbalancer_id                = azurerm_lb.gateway.id
  protocol                       = "All"
  frontend_port                  = 0
  backend_port                   = 0
  frontend_ip_configuration_name = "gateway-ip"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.nva.id]
  probe_id                       = azurerm_lb_probe.gateway.id
}