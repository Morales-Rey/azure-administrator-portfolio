resource "azurerm_consumption_budget_subscription" "labs" {
  name            = "budget-az104-labs"
  subscription_id = data.azurerm_subscription.current.id
  amount          = 5
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
    end_date   = "2028-11-30T00:00:00Z"
  }
  notification {
    threshold      = 50
    operator       = "GreaterThan"
    contact_emails = [var.budget_email]
  }

  notification {
    threshold      = 80
    operator       = "GreaterThan"
    contact_emails = [var.budget_email]
  }

  notification {
    threshold      = 100
    operator       = "GreaterThan"
    contact_emails = [var.budget_email]
  }



}