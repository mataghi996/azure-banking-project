resource "azurerm_linux_virtual_machine_scale_set" "business" {
  name                = "vmss-banking-business"
  resource_group_name = azurerm_resource_group.banking.name
  location            = azurerm_resource_group.banking.location
  sku                 = "Standard_B2s"
  instances           = 3
  admin_username      = "azureuser"
  custom_data = base64encode(templatefile("${path.module}/business.sh", {
    sql_endpoint = "${azurerm_mssql_failover_group.banking.name}.database.windows.net"
    sql_database = azurerm_mssql_database.banking.name
  }))
  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand("~/.ssh/id_rsa.pub"))
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "business-nic"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = azurerm_subnet.business.id

      load_balancer_backend_address_pool_ids = [
        azurerm_lb_backend_address_pool.business.id
      ]
    }
  }
}