variable "subscription_id" {
  description = "ID de la suscripción de Azure"
  type        = string

}

variable "budget_email" {
  description = "Correo que recibe las alertas de presupuesto"
  type        = string
  sensitive   = true
}

variable "location" {
  description = "Region de los grupos de recursos"
  type        = string
  default     = "eastus"
}
