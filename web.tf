resource "azurerm_linux_virtual_machine_scale_set" "web" {
  name                = "vmss-banking-web"
  resource_group_name = azurerm_resource_group.banking.name
  location            = azurerm_resource_group.banking.location
  sku                 = "Standard_B2s"
  instances           = 3
  admin_username      = "azureuser"
  custom_data         = base64encode(file("${path.module}/web.sh"))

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
    name    = "web-nic"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = azurerm_subnet.web.id

      load_balancer_backend_address_pool_ids = [
        azurerm_lb_backend_address_pool.web.id
      ]
    }
  }
}