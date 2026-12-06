terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  backend "azurerm" {
    storage_account_name = "stjobhunttfstate21273"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
    use_azuread_auth     = true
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