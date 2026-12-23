# Directiva integrada: "Require a tag on resource groups"
data "azurerm_policy_definition_built_in" "require_rg_tag" {
  name = "96670d01-0a4d-4649-9c89-2d3abc0a5025"

}

resource "azurerm_subscription_policy_assignment" "require_environment" {
  name                 = "pa-require-environment-tag-rg"
  display_name         = "Require Environment tag on resource groups"
  description          = "Exige la etiqueta Environment en todos los grupos de recursos."
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition_built_in.require_rg_tag.id

  parameters = jsonencode({
    tagName = { value = "Environment" }
  })

}

# Directiva integrada: "Allowed locations"
data "azurerm_policy_definition_built_in" "allowed_locations" {
  name = "e56962a6-4747-49cd-b67b-bf8b01975c4c"
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  name                 = "pa-allowed-locations"
  display_name         = "Allowed locations for resources"
  description          = "Restringe el despliegue de recursos a las regiones aprobadas."
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition_built_in.allowed_locations.id

  parameters = jsonencode({
    listOfAllowedLocations = { value = ["eastus", "eastus2"] }
  })


}