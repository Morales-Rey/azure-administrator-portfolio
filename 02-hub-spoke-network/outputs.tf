output "nva_public_ip" {
  description = "IP pública de la NVA"
  value       = azurerm_public_ip.nva.ip_address
}

output "ssh_config" {
  description = "Configuración para entrar por SSH a las tres máquinas"
  value       = <<-EOT
    Host vm-nva
      HostName ${azurerm_public_ip.nva.ip_address}

    Host vm-app
      HostName ${module.spoke_app.vm_private_ip}
      ProxyJump vm-nva

    Host vm-datos
      HostName ${module.spoke_datos.vm_private_ip}
      ProxyJump vm-nva

    Host *
      User azureuser
      IdentityFile ~/.ssh/azlab
      IdentitiesOnly yes
      StrictHostKeyChecking accept-new
      UserKnownHostsFile ./known_hosts_lab
  EOT
}
