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