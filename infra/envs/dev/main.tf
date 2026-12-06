terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "jobhunt" {
  name     = "rg-jobhunt-dev"
  location = "australiaeast"
  tags = {
    project    = "jobhunt"
    managed_by = "terraform"
  }
}

data "azurerm_subscription" "current" {}

resource "azurerm_consumption_budget_subscription" "shield" {
  name            = "budget-jobhunt-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = 1
  time_grain      = "Monthly"
  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 50
    threshold_type = "Actual"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 100
    threshold_type = "Forecasted"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
}

resource "azurerm_consumption_budget_resource_group" "jobhunt" {
  name              = "budget-rg-jobhunt-dev"
  resource_group_id = azurerm_resource_group.jobhunt.id
  amount            = 1
  time_grain        = "Monthly"
  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 80
    threshold_type = "Actual"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
}