resource "azurerm_application_insights" "anutimetable" {
  sampling_percentage                  = 0
  application_type                     = "web"
  daily_data_cap_in_gb                 = 100
  daily_data_cap_notifications_enabled = true
  force_customer_storage_for_profiler  = false
  internet_ingestion_enabled           = true
  internet_query_enabled               = true
  ip_masking_enabled                   = true
  local_authentication_enabled         = true
  location                             = "australiacentral"
  name                                 = "anutimetable"
  resource_group_name                  = azurerm_resource_group.anutimetable.name
  retention_in_days                    = 90
  workspace_id                         = "/subscriptions/0564a0a2-a720-4b20-ae93-91af70171c2d/resourceGroups/rg-sharedservices/providers/Microsoft.OperationalInsights/workspaces/law-mgmt-aue"
}

resource "azurerm_api_management" "apim_anutimetable" {
  client_certificate_enabled    = false
  gateway_disabled              = false
  location                      = "australiaeast"
  name                          = "apim-anutimetable"
  notification_sender_email     = "apimgmt-noreply@mail.windowsazure.com"
  public_network_access_enabled = true
  publisher_email               = "tom@tplant.com.au"
  publisher_name                = "ANU CSSA"
  resource_group_name           = azurerm_resource_group.anutimetable.name
  sku_name                      = "Consumption_0"
  virtual_network_type          = "None"
  hostname_configuration {
    proxy {
      default_ssl_binding          = true
      host_name                    = "apim-anutimetable.azure-api.net"
      negotiate_client_certificate = false
    }
  }
  protocols {
    http2_enabled = true
  }
  security {
    backend_ssl30_enabled                               = false
    backend_tls10_enabled                               = false
    backend_tls11_enabled                               = false
    frontend_ssl30_enabled                              = false
    frontend_tls10_enabled                              = false
    frontend_tls11_enabled                              = false
    tls_ecdhe_ecdsa_with_aes128_cbc_sha_ciphers_enabled = false
    tls_ecdhe_ecdsa_with_aes256_cbc_sha_ciphers_enabled = false
    tls_ecdhe_rsa_with_aes128_cbc_sha_ciphers_enabled   = false
    tls_ecdhe_rsa_with_aes256_cbc_sha_ciphers_enabled   = false
    tls_rsa_with_aes128_cbc_sha256_ciphers_enabled      = false
    tls_rsa_with_aes128_cbc_sha_ciphers_enabled         = false
    tls_rsa_with_aes128_gcm_sha256_ciphers_enabled      = false
    tls_rsa_with_aes256_cbc_sha256_ciphers_enabled      = false
    tls_rsa_with_aes256_cbc_sha_ciphers_enabled         = false
    tls_rsa_with_aes256_gcm_sha384_ciphers_enabled      = false
    triple_des_ciphers_enabled                          = false
  }
}

resource "azurerm_resource_group" "anutimetable" {
  location = "australiacentral"
  name     = "anutimetable"
}

resource "azurerm_static_web_app" "anutimetable_dot_com" {
  configuration_file_changes_enabled = true
  location                           = "eastasia"
  name                               = "anutimetable-dot-com"
  preview_environments_enabled       = true
  public_network_access_enabled      = true
  resource_group_name                = azurerm_resource_group.anutimetable.name
  sku_size                           = "Free"
  sku_tier                           = "Free"
  tags = {
    "hidden-link: /app-insights-conn-string"         = "InstrumentationKey=57fd01e6-533a-461a-83b4-2cfc66d0d279;IngestionEndpoint=https://australiacentral-0.in.applicationinsights.azure.com/;LiveEndpoint=https://australiacentral.livediagnostics.monitor.azure.com/"
    "hidden-link: /app-insights-instrmentation-key"  = "57fd01e6-533a-461a-83b4-2cfc66d0d279"
    "hidden-link: /app-insights-instrumentation-key" = "57fd01e6-533a-461a-83b4-2cfc66d0d279"
    "hidden-link: /app-insights-resource-id"         = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/anutimetable/providers/microsoft.insights/components/anutimetable"
  }

  lifecycle {
    ignore_changes = [app_settings, repository_branch, repository_url]
  }
}

import {
  to = azurerm_application_insights.anutimetable
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/anutimetable/providers/Microsoft.Insights/components/anutimetable"
}

import {
  to = azurerm_api_management.apim_anutimetable
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/anutimetable/providers/Microsoft.ApiManagement/service/apim-anutimetable"
}

import {
  to = azurerm_resource_group.anutimetable
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/anutimetable"
}

import {
  to = azurerm_static_web_app.anutimetable_dot_com
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/anutimetable/providers/Microsoft.Web/staticSites/anutimetable-dot-com"
}
