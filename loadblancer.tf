resource "azurerm_public_ip" "frontend" {
  name                = "pip-banking-frontend"
  location            = azurerm_resource_group.banking.location
  resource_group_name = azurerm_resource_group.banking.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_lb" "frontend" {
  name                = "lb-banking-frontend"
  location            = azurerm_resource_group.banking.location
  resource_group_name = azurerm_resource_group.banking.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "frontend-ip"
    public_ip_address_id = azurerm_public_ip.frontend.id

    gateway_load_balancer_frontend_ip_configuration_id = azurerm_lb.gateway.frontend_ip_configuration[0].id
  }
}

resource "azurerm_lb_backend_address_pool" "web" {
  name            = "web-backend-pool"
  loadbalancer_id = azurerm_lb.frontend.id
}

resource "azurerm_lb_probe" "web" {
  name            = "web-health-probe"
  loadbalancer_id = azurerm_lb.frontend.id
  protocol        = "Tcp"
  port            = 80
}

resource "azurerm_lb_rule" "web" {
  name                           = "http-rule"
  loadbalancer_id                = azurerm_lb.frontend.id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "frontend-ip"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.web.id]
  probe_id                       = azurerm_lb_probe.web.id
}

resource "azurerm_lb" "backend" {
  name                = "lb-banking-backend"
  location            = azurerm_resource_group.banking.location
  resource_group_name = azurerm_resource_group.banking.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                          = "backend-ip"
    subnet_id                     = azurerm_subnet.business.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.20.3.10"
  }
}

resource "azurerm_lb_backend_address_pool" "business" {
  name            = "business-backend-pool"
  loadbalancer_id = azurerm_lb.backend.id
}

resource "azurerm_lb_probe" "business" {
  name            = "business-health-probe"
  loadbalancer_id = azurerm_lb.backend.id
  protocol        = "Tcp"
  port            = 8080
}

resource "azurerm_lb_rule" "business" {
  name                           = "api-rule"
  loadbalancer_id                = azurerm_lb.backend.id
  protocol                       = "Tcp"
  frontend_port                  = 8080
  backend_port                   = 8080
  frontend_ip_configuration_name = "backend-ip"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.business.id]
  probe_id                       = azurerm_lb_probe.business.id
}