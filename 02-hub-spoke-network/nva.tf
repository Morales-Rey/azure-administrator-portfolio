resource "azurerm_public_ip" "nva" {
  name                = "pip-nva"
  resource_group_name = azurerm_resource_group.red.name
  location            = azurerm_resource_group.red.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

resource "azurerm_network_security_group" "nva" {
  name                = "nsg-nva"
  resource_group_name = azurerm_resource_group.red.name
  location            = azurerm_resource_group.red.location
  tags                = local.tags

  security_rule {
    name                       = "allow-ssh-admin"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = "${var.admin_ip}/32"
    source_port_range          = "*"
    destination_address_prefix = local.nva_ip
    destination_port_range     = "22"
  }

  security_rule {
    name                       = "allow-spokes-transit"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_address_prefixes    = ["10.21.0.0/24", "10.22.0.0/24"]
    source_port_range          = "*"
    destination_address_prefix = "*"
    destination_port_range     = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "nva" {
  subnet_id                 = azurerm_subnet.nva.id
  network_security_group_id = azurerm_network_security_group.nva.id
}

resource "azurerm_network_interface" "nva" {
  name                  = "nic-nva"
  resource_group_name   = azurerm_resource_group.red.name
  location              = azurerm_resource_group.red.location
  ip_forwarding_enabled = true
  tags                  = local.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.nva.id
    private_ip_address_allocation = "Static"
    private_ip_address            = local.nva_ip
    public_ip_address_id          = azurerm_public_ip.nva.id
  }
}

resource "azurerm_linux_virtual_machine" "nva" {
  name                  = "vm-nva"
  resource_group_name   = azurerm_resource_group.red.name
  location              = azurerm_resource_group.red.location
  size                  = var.vm_size
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.nva.id]
  disk_controller_type  = "NVMe"
  custom_data           = filebase64("${path.module}/cloud-init/nva.yaml")
  tags                  = local.tags

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  depends_on = [azurerm_subnet_network_security_group_association.nva]
}
