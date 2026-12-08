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
    key                  = "prod.terraform.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_consumption_budget_resource_group" "cv" {
  name              = "budget-rg-${var.project}-${var.app}-${var.environment}"
  resource_group_id = azurerm_resource_group.cv.id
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

resource "azurerm_resource_group" "cv" {
  name     = "rg-${var.project}-${var.app}-${var.environment}"
  location = var.location
  tags = {
    project     = var.project
    app         = var.app
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "azurerm_static_web_app" "cv" {
  name                = "stapp-${var.project}-${var.app}-${var.environment}"
  resource_group_name = azurerm_resource_group.cv.name
  location            = var.static_site_location
  sku_tier            = "Free"
  sku_size            = "Free"
  tags                = azurerm_resource_group.cv.tags
}