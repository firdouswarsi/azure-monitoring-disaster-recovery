terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6.0"
    }
  }

  backend "azurerm" {
    # Dynamically injected by Azure DevOps pipeline via -backend-config
  }
}

provider "azurerm" {
  features {
    recovery_vault {
      purge_protected_items_from_vault_on_destroy = false
    }
  }
}
