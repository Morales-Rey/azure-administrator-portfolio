variable "name" {
  description = "Nombre corto del spoke"
  type        = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "address_space" {
  description = "Red del spoke en formato CIDR"
  type        = string
}

variable "hub_vnet_id" {
  type = string
}

variable "hub_vnet_name" {
  type = string
}

variable "nva_ip" {
  description = "IP privada de la NVA, siguiente salto de todo el tráfico"
  type        = string
}

variable "vm_size" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "custom_data" {
  description = "Configuración inicial de la máquina, en base64"
  type        = string
  default     = null
}

variable "tags" {
  type = map(string)
}
