resource "azurerm_dev_test_global_vm_shutdown_schedule" "vm_shared" {
  daily_recurrence_time = "0200"
  enabled               = true
  location              = "australiaeast"
  timezone              = "AUS Eastern Standard Time"
  virtual_machine_id    = azurerm_windows_virtual_machine.vm_shared.id
  notification_settings {
    enabled         = false
    time_in_minutes = 30
  }
}

resource "azurerm_consumption_budget_subscription" "monthly" {
  amount          = 150
  etag            = "\"1d84350a33fd6d6\""
  name            = "20pm"
  subscription_id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d"
  time_grain      = "Monthly"
  notification {
    contact_emails = ["tom@tplant.com.au"]
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 100
    threshold_type = "Forecasted"
  }
  notification {
    contact_emails = ["tom@tplant.com.au"]
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 60
    threshold_type = "Actual"
  }
  time_period {
    end_date   = "2031-08-31T00:00:00Z"
    start_date = "2021-09-01T00:00:00Z"
  }
}

import {
  to = azurerm_dev_test_global_vm_shutdown_schedule.vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.DevTestLab/schedules/shutdown-computevm-vm-shared"
}

import {
  to = azurerm_consumption_budget_subscription.monthly
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/providers/Microsoft.Consumption/budgets/20pm"
}
