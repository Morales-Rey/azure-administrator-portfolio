output "vm_private_ip" {
  value = azurerm_network_interface.spoke.private_ip_address
}

output "nsg_name" {
  value = azurerm_network_security_group.spoke.name
}
