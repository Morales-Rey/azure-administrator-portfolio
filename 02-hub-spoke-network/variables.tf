variable "subscription_id" {
  description = "ID de la suscripción de Azure"
  type        = string
}

variable "admin_ip" {
  description = "IP pública desde la que se permite SSH, sin máscara"
  type        = string
  sensitive   = true
}

variable "ssh_public_key_path" {
  description = "Ruta de la llave pública SSH"
  type        = string
  default     = "~/.ssh/azlab.pub"
}

variable "location" {
  description = "Región de los recursos"
  type        = string
  default     = "eastus"
}

variable "vm_size" {
  description = "Tamaño de las máquinas virtuales"
  type        = string
  default     = "Standard_F1als_v7"
}
