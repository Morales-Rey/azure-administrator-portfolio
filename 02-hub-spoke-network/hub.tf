locals {
  nva_ip = "10.20.0.4"

  tags = {
    Project     = "AZ104-Portfolio"
    ManagedBy   = "ReyMorales"
    CostCenter  = "AZ104-Labs"
    Environment = "Lab"
  }
}

resource "azurerm_resource_group" "red" {
  name     = "rg-az104-hubspoke-lab"
  location = var.location
  tags     = local.tags
}

resource "azurerm_network_watcher" "este" {
  name                = "nw-eastus"
  resource_group_name = azurerm_resource_group.red.name
  location            = azurerm_resource_group.red.location
  tags                = local.tags
}

resource "azurerm_virtual_network" "hub" {
  name                = "vnet-hub"
  resource_group_name = azurerm_resource_group.red.name
  location            = azurerm_resource_group.red.location
  address_space       = ["10.20.0.0/24"]
  tags                = local.tags

  depends_on = [azurerm_network_watcher.este]
}

resource "azurerm_subnet" "nva" {
  name                 = "snet-nva"
  resource_group_name  = azurerm_resource_group.red.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = ["10.20.0.0/27"]
}
