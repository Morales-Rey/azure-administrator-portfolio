module "spoke_app" {
  source = "./modules/spoke"

  name                = "app"
  resource_group_name = azurerm_resource_group.red.name
  location            = azurerm_resource_group.red.location
  address_space       = "10.21.0.0/24"
  hub_vnet_id         = azurerm_virtual_network.hub.id
  hub_vnet_name       = azurerm_virtual_network.hub.name
  nva_ip              = local.nva_ip
  vm_size             = var.vm_size
  ssh_public_key      = file(pathexpand(var.ssh_public_key_path))
  tags                = local.tags
}

module "spoke_datos" {
  source = "./modules/spoke"

  name                = "datos"
  resource_group_name = azurerm_resource_group.red.name
  location            = azurerm_resource_group.red.location
  address_space       = "10.22.0.0/24"
  hub_vnet_id         = azurerm_virtual_network.hub.id
  hub_vnet_name       = azurerm_virtual_network.hub.name
  nva_ip              = local.nva_ip
  vm_size             = var.vm_size
  ssh_public_key      = file(pathexpand(var.ssh_public_key_path))
  custom_data         = filebase64("${path.module}/cloud-init/datos.yaml")
  tags                = local.tags
}

# Paso 2.4: escribe aqui la regla "datos_desde_app"
resource "azurerm_network_security_rule" "datos_desde_app" {
  name                        = "allow-app-8080"
  resource_group_name         = azurerm_resource_group.red.name
  network_security_group_name = module.spoke_datos.nsg_name
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_address_prefix       = "10.21.0.0/24"
  source_port_range           = "*"
  destination_address_prefix  = "10.22.0.0/24"
  destination_port_range      = "8080"

}