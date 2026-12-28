resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-${var.name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = [var.address_space]
  tags                = var.tags
}

resource "azurerm_subnet" "spoke" {
  name                            = "snet-${var.name}"
  resource_group_name             = var.resource_group_name
  virtual_network_name            = azurerm_virtual_network.spoke.name
  address_prefixes                = [cidrsubnet(var.address_space, 3, 0)]
  default_outbound_access_enabled = false
}

# Peering en ambos sentidos
resource "azurerm_virtual_network_peering" "spoke_a_hub" {
  name                      = "peer-${var.name}-a-hub"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.spoke.name
  remote_virtual_network_id = var.hub_vnet_id
  allow_forwarded_traffic   = true
}

resource "azurerm_virtual_network_peering" "hub_a_spoke" {
  name                      = "peer-hub-a-${var.name}"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = var.hub_vnet_name
  remote_virtual_network_id = azurerm_virtual_network.spoke.id
}

# Todo el tráfico sale por la NVA
resource "azurerm_route_table" "spoke" {
  name                = "rt-${var.name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags

  route {
    name                   = "todo-por-la-nva"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.nva_ip
  }
}

resource "azurerm_subnet_route_table_association" "spoke" {
  subnet_id      = azurerm_subnet.spoke.id
  route_table_id = azurerm_route_table.spoke.id
}

resource "azurerm_network_security_group" "spoke" {
  name                = "nsg-${var.name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_network_security_rule" "ssh_desde_nva" {
  name                        = "allow-ssh-nva"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.spoke.name
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_address_prefix       = var.nva_ip
  source_port_range           = "*"
  destination_address_prefix  = var.address_space
  destination_port_range      = "22"
}

# Permite que la NVA responda a tracepath
resource "azurerm_network_security_rule" "icmp_desde_nva" {
  name                        = "allow-icmp-nva"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.spoke.name
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Icmp"
  source_address_prefix       = var.nva_ip
  source_port_range           = "*"
  destination_address_prefix  = var.address_space
  destination_port_range      = "*"
}

resource "azurerm_network_security_rule" "negar_lo_demas" {
  name                        = "deny-all-inbound"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.spoke.name
  priority                    = 4000
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_address_prefix       = "*"
  source_port_range           = "*"
  destination_address_prefix  = "*"
  destination_port_range      = "*"
}

resource "azurerm_subnet_network_security_group_association" "spoke" {
  subnet_id                 = azurerm_subnet.spoke.id
  network_security_group_id = azurerm_network_security_group.spoke.id
}

resource "azurerm_network_interface" "spoke" {
  name                = "nic-${var.name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.spoke.id
    private_ip_address_allocation = "Static"
    private_ip_address            = cidrhost(var.address_space, 4)
  }
}

resource "azurerm_linux_virtual_machine" "spoke" {
  name                  = "vm-${var.name}"
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.spoke.id]
  disk_controller_type  = "NVMe"
  custom_data           = var.custom_data
  tags                  = var.tags

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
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

  depends_on = [
    azurerm_subnet_route_table_association.spoke,
    azurerm_subnet_network_security_group_association.spoke,
  ]
}
