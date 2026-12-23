import {
  to = azurerm_resource_group.dev
  id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-az104-governance-dev"
}

import {
  to = azurerm_resource_group.prod
  id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-az104-governance-prod"
}

import {
  to = azurerm_management_lock.prod
  id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-az104-governance-prod/providers/Microsoft.Authorization/locks/lock-prevent-accidental-deletion"
}

import {
  to = azurerm_consumption_budget_subscription.labs
  id = "/subscriptions/${var.subscription_id}/providers/Microsoft.Consumption/budgets/budget-az104-labs"
}

import {
  to = azurerm_subscription_policy_assignment.require_environment
  id = "/subscriptions/${var.subscription_id}/providers/Microsoft.Authorization/policyAssignments/pa-require-environment-tag-rg"
}
import {
  to = azurerm_subscription_policy_assignment.allowed_locations
  id = "/subscriptions/${var.subscription_id}/providers/Microsoft.Authorization/policyAssignments/pa-allowed-locations"
}
