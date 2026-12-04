resource "azurerm_service_plan" "spotify_public_likes" {
  location                        = "australiacentral"
  name                            = "ASP-spotifypubliclikes-b797"
  os_type                         = "Windows"
  per_site_scaling_enabled        = false
  premium_plan_auto_scale_enabled = false
  resource_group_name             = azurerm_resource_group.spotify_public_likes.name
  sku_name                        = "Y1"
  zone_balancing_enabled          = false
}

resource "azurerm_resource_group" "spotify_public_likes" {
  location = "eastus"
  name     = "spotify-public-likes"
}

resource "azurerm_cosmosdb_account" "spotify" {
  access_key_metadata_writes_enabled    = true
  analytical_storage_enabled            = false
  automatic_failover_enabled            = false
  burst_capacity_enabled                = false
  default_identity_type                 = "FirstPartyIdentity"
  free_tier_enabled                     = true
  is_virtual_network_filter_enabled     = false
  kind                                  = "GlobalDocumentDB"
  local_authentication_enabled          = true
  location                              = "australiacentral"
  minimal_tls_version                   = "Tls12"
  multiple_write_locations_enabled      = false
  name                                  = "spotify"
  network_acl_bypass_for_azure_services = false
  offer_type                            = "Standard"
  partition_merge_enabled               = false
  public_network_access_enabled         = true
  resource_group_name                   = azurerm_resource_group.spotify_public_likes.name
  tags = {
    hidden-cosmos-mmspecial = ""
    CosmosAccountType       = "Production"
    defaultExperience       = "Core (SQL)"
  }
  backup {
    interval_in_minutes = 240
    retention_in_hours  = 8
    storage_redundancy  = "Geo"
    type                = "Periodic"
  }
  consistency_policy {
    consistency_level       = "Session"
    max_interval_in_seconds = 5
    max_staleness_prefix    = 100
  }
  geo_location {
    failover_priority = 0
    location          = "australiacentral"
    zone_redundant    = false
  }
}

resource "azurerm_storage_account" "storageaccountspoti8e63" {
  public_network_access             = "Enabled"
  account_kind                      = "Storage"
  account_replication_type          = "LRS"
  account_tier                      = "Standard"
  allow_nested_items_to_be_public   = true
  cross_tenant_replication_enabled  = false
  default_to_oauth_authentication   = false
  dns_endpoint_type                 = "Standard"
  https_traffic_only_enabled        = true
  infrastructure_encryption_enabled = false
  is_hns_enabled                    = false
  large_file_share_enabled          = false
  local_user_enabled                = true
  location                          = "australiacentral"
  min_tls_version                   = "TLS1_2"
  name                              = "storageaccountspoti8e63"
  nfsv3_enabled                     = false
  queue_encryption_key_type         = "Service"
  resource_group_name               = azurerm_resource_group.spotify_public_likes.name
  sftp_enabled                      = false
  shared_access_key_enabled         = true
  smb_oauth_enabled                 = false
  table_encryption_key_type         = "Service"
  blob_properties {
    change_feed_enabled      = false
    last_access_time_enabled = false
    versioning_enabled       = false
  }
  network_rules {
    bypass         = ["None"]
    default_action = "Allow"
  }
}

# azurerm's function app shows app settings, and their secrets, in plans
resource "azapi_resource" "spotify_public_likes" {
  type      = "Microsoft.Web/sites@2025-03-01"
  name      = "spotify-public-likes"
  parent_id = azurerm_resource_group.spotify_public_likes.id
  location  = "australiacentral"

  body = {
    kind = "functionapp"
    properties = {
      serverFarmId = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/spotify-public-likes/providers/Microsoft.Web/serverfarms/ASP-spotifypubliclikes-b797"
      httpsOnly    = true
    }
  }
}

import {
  to = azurerm_service_plan.spotify_public_likes
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/spotify-public-likes/providers/Microsoft.Web/serverFarms/ASP-spotifypubliclikes-b797"
}

import {
  to = azurerm_resource_group.spotify_public_likes
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/spotify-public-likes"
}

import {
  to = azurerm_cosmosdb_account.spotify
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/spotify-public-likes/providers/Microsoft.DocumentDB/databaseAccounts/spotify"
}

import {
  to = azurerm_storage_account.storageaccountspoti8e63
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/spotify-public-likes/providers/Microsoft.Storage/storageAccounts/storageaccountspoti8e63"
}

import {
  to = azapi_resource.spotify_public_likes
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/spotify-public-likes/providers/Microsoft.Web/sites/spotify-public-likes"
}
