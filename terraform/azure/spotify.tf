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
    CosmosAccountType = "Production"
    defaultExperience = "Core (SQL)"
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

resource "azurerm_windows_function_app" "spotify_public_likes" {
  builtin_logging_enabled                        = false
  client_certificate_enabled                     = false
  client_certificate_mode                        = "Required"
  content_share_force_disabled                   = false
  enabled                                        = true
  end_to_end_tls_encryption_enabled              = false
  ftp_publish_basic_authentication_enabled       = true
  functions_extension_version                    = "~3"
  https_only                                     = true
  location                                       = "australiacentral"
  name                                           = "spotify-public-likes"
  public_network_access_enabled                  = true
  resource_group_name                            = azurerm_resource_group.spotify_public_likes.name
  service_plan_id                                = azurerm_service_plan.spotify_public_likes.id
  storage_account_name                           = "storageaccountspoti8e63"
  storage_uses_managed_identity                  = false
  virtual_network_backup_restore_enabled         = false
  vnet_image_pull_enabled                        = false
  webdeploy_publish_basic_authentication_enabled = true
  auth_settings {
    enabled             = false
    token_store_enabled = false
  }
  site_config {
    always_on                        = false
    default_documents                = ["Default.htm", "Default.html", "Default.asp", "index.htm", "index.html", "iisstart.htm", "default.aspx", "index.php"]
    elastic_instance_minimum         = 1
    ftps_state                       = "AllAllowed"
    http2_enabled                    = false
    load_balancing_mode              = "LeastRequests"
    managed_pipeline_mode            = "Integrated"
    minimum_tls_version              = "1.2"
    pre_warmed_instance_count        = 1
    remote_debugging_enabled         = false
    runtime_scale_monitoring_enabled = false
    scm_minimum_tls_version          = "1.0"
    scm_use_main_ip_restriction      = false
    use_32_bit_worker                = true
    vnet_route_all_enabled           = false
    websockets_enabled               = false
    application_stack {
      node_version = "~12"
    }
    cors {
      allowed_origins     = ["https://functions-next.azure.com", "https://functions-staging.azure.com", "https://functions.azure.com"]
      support_credentials = false
    }
  }

  lifecycle {
    ignore_changes = [app_settings]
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
  to = azurerm_windows_function_app.spotify_public_likes
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/spotify-public-likes/providers/Microsoft.Web/sites/spotify-public-likes"
}
