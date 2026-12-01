resource "azurerm_resource_group" "vm_ctf_personal_2_aucentral_group" {
  location = "australiaeast"
  name     = "vm-ctf-personal-2-aucentral_group"
}

resource "azurerm_network_security_group" "pecanctf_vm_shared" {
  location            = "australiaeast"
  name                = "vm-shared-nsg"
  resource_group_name = azurerm_resource_group.rg_pecanctf.name
  security_rule = [{
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "3389"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "RDP"
    priority                                   = 300
    protocol                                   = "Tcp"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
  }]
}

resource "azurerm_aadb2c_directory" "pecanplusdev" {
  data_residency_location = "Australia"
  domain_name             = "pecanplusdev.onmicrosoft.com"
  resource_group_name     = azurerm_resource_group.rg_pecanctf.name
  sku_name                = "PremiumP1"
}

resource "azurerm_network_security_group" "vm_ctf_personal_2_aucentral" {
  location            = "australiaeast"
  name                = "vm-ctf-personal-2-aucentral-nsg"
  resource_group_name = azurerm_resource_group.vm_ctf_personal_2_aucentral_group.name
  security_rule = [{
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "22"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "SSH"
    priority                                   = 300
    protocol                                   = "Tcp"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
  }]
}

resource "azurerm_virtual_network" "pecanctf_vm_shared" {
  address_space                  = ["10.0.0.0/16"]
  location                       = "australiaeast"
  name                           = "vm-shared-vnet"
  private_endpoint_vnet_policies = "Disabled"
  resource_group_name            = azurerm_resource_group.rg_pecanctf.name
  subnet = [{
    address_prefixes                              = ["10.0.0.0/24"]
    default_outbound_access_enabled               = false
    delegation                                    = []
    id                                            = null
    name                                          = "default"
    private_endpoint_network_policies             = "Disabled"
    private_link_service_network_policies_enabled = true
    route_table_id                                = null
    security_group                                = null
    service_endpoint                              = []
    service_endpoint_policy_ids                   = []
  }]
}

resource "azurerm_resource_group" "rg_pecanctf" {
  location = "australiaeast"
  name     = "rg-pecanctf"
}

resource "azurerm_virtual_network" "vm_ctf_personal_2_aucentral" {
  address_space                  = ["10.2.0.0/16"]
  location                       = "australiaeast"
  name                           = "vm-ctf-personal-2-aucentral-vnet"
  private_endpoint_vnet_policies = "Disabled"
  resource_group_name            = azurerm_resource_group.vm_ctf_personal_2_aucentral_group.name
  subnet = [{
    address_prefixes                              = ["10.2.0.0/24"]
    default_outbound_access_enabled               = false
    delegation                                    = []
    id                                            = null
    name                                          = "default"
    private_endpoint_network_policies             = "Disabled"
    private_link_service_network_policies_enabled = true
    route_table_id                                = null
    security_group                                = null
    service_endpoint                              = []
    service_endpoint_policy_ids                   = []
  }]
}

import {
  to = azurerm_resource_group.vm_ctf_personal_2_aucentral_group
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/vm-ctf-personal-2-aucentral_group"
}

import {
  to = azurerm_network_security_group.pecanctf_vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-pecanctf/providers/Microsoft.Network/networkSecurityGroups/vm-shared-nsg"
}

import {
  to = azurerm_aadb2c_directory.pecanplusdev
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-pecanctf/providers/Microsoft.AzureActiveDirectory/b2cDirectories/pecanplusdev.onmicrosoft.com"
}

import {
  to = azurerm_network_security_group.vm_ctf_personal_2_aucentral
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/vm-ctf-personal-2-aucentral_group/providers/Microsoft.Network/networkSecurityGroups/vm-ctf-personal-2-aucentral-nsg"
}

import {
  to = azurerm_virtual_network.pecanctf_vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-pecanctf/providers/Microsoft.Network/virtualNetworks/vm-shared-vnet"
}

import {
  to = azurerm_resource_group.rg_pecanctf
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-pecanctf"
}

import {
  to = azurerm_virtual_network.vm_ctf_personal_2_aucentral
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/vm-ctf-personal-2-aucentral_group/providers/Microsoft.Network/virtualNetworks/vm-ctf-personal-2-aucentral-vnet"
}
