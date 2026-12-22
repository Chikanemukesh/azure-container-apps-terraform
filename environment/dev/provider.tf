terraform {
  required_version = ">= 1.9, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 4.30.0"
    }
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}
