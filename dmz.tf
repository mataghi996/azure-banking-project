# DMZ Network Virtual Appliances
# Two Ubuntu VMs connected to the Gateway Load Balancer.
# VXLAN-compatible appliance software must be configured
# before enabling live traffic inspection.

resource "azurerm_network_interface" "nva" {
  count = 2

  name                  = "nic-nva-${count.index + 1}"
  location              = azurerm_resource_group.banking.location
  resource_group_name   = azurerm_resource_group.banking.name
  ip_forwarding_enabled = true

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.dmz.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "nva" {
  count = 2

  name                = "vm-nva-${count.index + 1}"
  resource_group_name = azurerm_resource_group.banking.name
  location            = azurerm_resource_group.banking.location
  size                = "Standard_B2s"
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.nva[count.index].id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand("~/.ssh/id_rsa.pub"))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

resource "azurerm_network_interface_backend_address_pool_association" "nva" {
  count = 2

  network_interface_id    = azurerm_network_interface.nva[count.index].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.nva.id
}