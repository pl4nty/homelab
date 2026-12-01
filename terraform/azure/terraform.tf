resource "azurerm_user_assigned_identity" "terraform" {
  location            = "australiaeast"
  name                = "id-homelab-terraform"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
}

resource "azurerm_federated_identity_credential" "github_pull_request" {
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  name                      = "github-pull-request"
  subject                   = "repo:pl4nty/homelab:pull_request"
  user_assigned_identity_id = azurerm_user_assigned_identity.terraform.id
}

resource "azurerm_role_assignment" "terraform" {
  description        = "homelab terraform/azure CI"
  name               = "bfc4e5ef-bd39-482b-84af-1a5a220ed6a1"
  principal_id       = "42f22b61-70eb-4b46-aea2-59e8003bca08"
  principal_type     = "ServicePrincipal"
  role_definition_id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/providers/Microsoft.Authorization/roleDefinitions/b24988ac-6180-42a0-ab88-20f7382dd24c"
  scope              = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d"
}

resource "azurerm_federated_identity_credential" "github_main" {
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  name                      = "github-main"
  subject                   = "repo:pl4nty/homelab:ref:refs/heads/main"
  user_assigned_identity_id = azurerm_user_assigned_identity.terraform.id
}

import {
  to = azurerm_user_assigned_identity.terraform
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-homelab-terraform"
}

import {
  to = azurerm_federated_identity_credential.github_pull_request
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-homelab-terraform/federatedIdentityCredentials/github-pull-request"
}

import {
  to = azurerm_role_assignment.terraform
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/providers/Microsoft.Authorization/roleAssignments/bfc4e5ef-bd39-482b-84af-1a5a220ed6a1"
}

import {
  to = azurerm_federated_identity_credential.github_main
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-homelab-terraform/federatedIdentityCredentials/github-main"
}
