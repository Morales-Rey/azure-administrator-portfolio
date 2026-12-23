locals {
  common_tags = {
    Project    = "AZ104-Portfolio"
    ManagedBy  = "ReyMorales"
    CostCenter = "AZ104-Labs"
  }
}

data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "dev" {
  name     = "rg-az104-governance-dev"
  location = var.location

  tags = merge(local.common_tags, {
    Environment = "Development"
  })
}

resource "azurerm_resource_group" "prod" {
  name     = "rg-az104-governance-prod"
  location = var.location

  tags = merge(local.common_tags, {
    Environment = "Production"
  })

  lifecycle {
    prevent_destroy = true
  }

}

resource "azurerm_management_lock" "prod" {
  name       = "lock-prevent-accidental-deletion"
  scope      = azurerm_resource_group.prod.id
  lock_level = "CanNotDelete"
  notes      = "Impide eliminacion accidental del entorno de produccion."

  lifecycle {
    prevent_destroy = true
  }
}