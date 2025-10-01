
terraform {
  required_version = ">=1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~>3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.azure_credentials.subscription_id
  client_id       = var.azure_credentials.client_id
  client_secret   = var.azure_credentials.client_secret
  tenant_id       = var.azure_credentials.tenant_id
}

variable "azure_credentials" {
  description = "access credentials for an azure user"
  type = object({
    subscription_id = string
    client_id       = string
    client_secret   = string
    tenant_id       = string
  })
}

