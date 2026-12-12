terraform {
  required_version = ">= 1.13"

  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = "2.14.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
  }
}

# CI signs in as id-homelab-terraform with GitHub OIDC (ARM_USE_OIDC, ARM_CLIENT_ID)
provider "azurerm" {
  subscription_id                 = "8e8bbf73-03c1-44da-a079-6db5df3c079d"
  tenant_id                       = "e1166daa-6cda-4ed4-9879-ffdf77c51cf5"
  resource_provider_registrations = "none"
  features {}
}

provider "azapi" {
  subscription_id = "8e8bbf73-03c1-44da-a079-6db5df3c079d"
  tenant_id       = "e1166daa-6cda-4ed4-9879-ffdf77c51cf5"
}
