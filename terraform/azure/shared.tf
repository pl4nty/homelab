# Azure only reads a VM's password at creation, and these VMs already exist
resource "random_password" "vm" {
  length = 32
}

resource "azurerm_managed_disk" "vm_shared" {
  create_option                     = "FromImage"
  disk_iops_read_write              = 1100
  disk_mbps_read_write              = 125
  disk_size_gb                      = 256
  hyper_v_generation                = "V2"
  image_reference_id                = "/Subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/Providers/Microsoft.Compute/Locations/australiaeast/Publishers/microsoftwindowsdesktop/ArtifactTypes/VMImage/Offers/windows-11/Skus/win11-25h2-ent/Versions/26200.8875.260711"
  location                          = "australiaeast"
  name                              = "vm-shared_OsDisk_1_28d38338cdf44b02ae27804ed38d249a"
  network_access_policy             = "AllowAll"
  on_demand_bursting_enabled        = false
  optimized_frequent_attach_enabled = false
  os_type                           = "Windows"
  performance_plus_enabled          = false
  public_network_access_enabled     = true
  resource_group_name               = azurerm_resource_group.rg_sharedservices.name
  storage_account_type              = "Premium_LRS"
  tier                              = "P15"
  trusted_launch_enabled            = true
  zone                              = "1"

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_ssh_public_key" "work" {
  location            = "australiaeast"
  name                = "work"
  public_key          = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC3Ps8j3fJ34m+rQgab8lOh/wmCt5bKDIi96Ra8ZuXQxoQ38NUq3EKZMj9QKshWU9xyegy1jcGcMBXV7FG0Yw4Gv+J1tbzBOd2FQsfdnuxT410TkISYudrF+ETd1YyZd2cKam7EHnFfs3IZj1ouLo6b/FUIINcL2PLbG3QSJXpAKBv7xPQqcbyVp/KGiHaLNGMs38ffX4BHjq8G1epMA3l+fbf8rBvLFJ1Um+Lrtcy29KfUXO4WRIcClNuQaRKPUdRt9nNpqpo4eK9c4XB6BHFPYiZLMlYwHal647sRa4ot/rjC1CGGq95Bu98K7SN34Tt/mz2Jx5RDJbrgqfbPTwRA9Oqd7yLdWS1IntPOv0KsQHI+Bk2qxsCSxLIkLWkXFf6idTYZC54QNoMMLCezOE6g6aJSip0GhzwqnE2keaQ19vlnAN7fbvjWFbg0eLkSfSTFd5pRXM1PlDrsvLt1BWAS2guCwd9EpcMPDaHtZ33Sab6bvQ3NjKZRD0nAzLyAafE= generated-by-azure"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
}

resource "azurerm_network_security_group" "vm_shared_germany_linux" {
  location            = "australiaeast"
  name                = "vm-shared-germany-linux-nsg"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
  security_rule = [{
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "*"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "all"
    priority                                   = 330
    protocol                                   = "*"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "2099"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "test"
    priority                                   = 310
    protocol                                   = "*"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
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
    }, {
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "7777"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "test2"
    priority                                   = 320
    protocol                                   = "*"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
  }]
}

resource "azurerm_network_interface" "vm_shared_germany_win" {
  accelerated_networking_enabled = true
  ip_forwarding_enabled          = false
  location                       = "germanywestcentral"
  name                           = "vm-shared-germany-win637"
  resource_group_name            = azurerm_resource_group.rg_sharedservices.name
  ip_configuration {
    name                          = "ipconfig1"
    primary                       = true
    private_ip_address            = "172.16.0.4"
    private_ip_address_allocation = "Dynamic"
    private_ip_address_version    = "IPv4"
    public_ip_address_id          = azurerm_public_ip.vm_shared_germany_win.id
    subnet_id                     = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/virtualNetworks/vnet-germanywestcentral-1/subnets/snet-germanywestcentral-1"
  }
}

resource "azurerm_public_ip" "vm_shared" {
  allocation_method       = "Static"
  ddos_protection_mode    = "VirtualNetworkInherited"
  domain_name_label       = "vm-shared"
  idle_timeout_in_minutes = 4
  ip_version              = "IPv4"
  location                = "australiaeast"
  name                    = "vm-shared-ip"
  resource_group_name     = azurerm_resource_group.rg_sharedservices.name
  sku                     = "Standard"
  sku_tier                = "Regional"
  zones                   = ["1"]
}

resource "azurerm_ssh_public_key" "personal_payg" {
  location            = "australiacentral"
  name                = "personal-payg"
  public_key          = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCjxSc0JIbdjI/WhWET6LA2rICogfhBpPqpAVbG0pScBt7oF/Jkx3GdjQga97ICvsZq/eHXtYrDs1WygoRM1dYJxFMTLsiD7JcL0/Y4u79ZhWy9YO2FcQQvZYyFjDtZq5yYkHP9G6ilQyWQOwFsSdUHF7P7U3dxgXKe1szVkGgL3GhggmxO9HW+RQzl78X1o1PLN2r8ejfVzbsX7WUbxQ//2FfSr6WKBfVjtNySqPGfmiYkY1/PKfsy9YmGejCfLkA00Ml/eaKJaXgwH6WnBr0Nko1AOGVlYlTMNUWAx0RRK3CrBj98czpldenOvlWkZVDKiWyEqRexXsLyzICvfG0ewxXw0mw5utMZPu9NEjTvd+S75H9M1gl7Nw/XwXvw2WmNffUe6XB+yxuNoRQeVD2bKQOetQGQVALBnW0/8CWAzzITjp2HUz6oDwVjmpakQilLDsQEku7RRJefah0LECafsjFF3wxLVP9Dla5rpLhOMdGidP8FgtxYtBSvkoIvar0= generated-by-azure"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
}

resource "azurerm_log_analytics_workspace" "law_shared" {
  allow_resource_only_permissions         = true
  cmk_for_query_forced                    = false
  daily_quota_gb                          = -1
  immediate_data_purge_on_30_days_enabled = false
  internet_ingestion_access_type          = "Enabled"
  internet_query_access_type              = "Enabled"
  location                                = "australiaeast"
  name                                    = "law-shared"
  resource_group_name                     = azurerm_resource_group.rg_sharedservices.name
  retention_in_days                       = 30
  sku                                     = "PerGB2018"
}

resource "azurerm_network_security_group" "vmsharednsg101" {
  location            = "australiaeast"
  name                = "vmsharednsg101"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_virtual_network" "vnet_australiaeast_1" {
  address_space                  = ["172.16.0.0/16"]
  location                       = "australiaeast"
  name                           = "vnet-australiaeast-1"
  private_endpoint_vnet_policies = "Disabled"
  resource_group_name            = azurerm_resource_group.rg_sharedservices.name
  subnet = [{
    address_prefixes                              = ["172.16.0.0/24"]
    default_outbound_access_enabled               = false
    delegation                                    = []
    id                                            = null
    name                                          = "snet-australiaeast-1"
    private_endpoint_network_policies             = "Disabled"
    private_link_service_network_policies_enabled = true
    route_table_id                                = null
    security_group                                = null
    service_endpoint                              = []
    service_endpoint_policy_ids                   = []
  }]
}

resource "azurerm_ssh_public_key" "vm_shared_germany_linux_key" {
  location            = "australiaeast"
  name                = "vm-shared-germany-linux_key"
  public_key          = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDEU2mXFElnWMhVk0A5TNuFPxJ2YRQG45qcJLDdGMlbjetvfm7yusHaCCWiniOJjbhUNgXYQy/fAKw52w1pEhy26W/56nv9Jp94+/5ww+/WURBPPPQIEb46wh6rW4D7eXKk2fdwj1b3KIQ5KoRN/eOICF5j26et0P24AX6P5qhyB9FwwR41T5uK6vIxMqN3hXwaGJmp6fqMpMTkpeKMlo3nzZbVAeYk56QljqZ28uXIccjjIzMaXjdziUIJLNzY2WMKuJ1feftXk/ihuA2gfdcZUFHjm4NGB7/ylOflXV36H72sgiVFaUjE3VG8GChTwO+orQcSoeTpZ/jqDpdvyrEVhWLoIflElqqCWY2/fNQqJEj9uaLkb9JI/6MJxj5s5WeW7Udr3/ypGzuuSIiUJ6APKG63lLR2WnYPNomltprDinnluQ+NTD8gf8jOQDK63mYMZiU+Z+aXO+6+Z6eE2azrIoDvwnd/dUFyTJfb75vREHpHR4AGDzjFkU3K8eXFlMU= generated-by-azure"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
}

resource "azurerm_network_security_group" "vm_ctf_ecsc" {
  location            = "polandcentral"
  name                = "vm-ctf-ecsc-nsg"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_resource_group" "rg_sharedservices" {
  location = "australiaeast"
  name     = "rg-sharedservices"
}

resource "azurerm_application_insights" "unzipeverything" {
  application_type                     = "web"
  daily_data_cap_in_gb                 = 100
  daily_data_cap_notifications_enabled = true
  force_customer_storage_for_profiler  = false
  internet_ingestion_enabled           = true
  internet_query_enabled               = true
  ip_masking_enabled                   = true
  local_authentication_enabled         = true
  location                             = "australiaeast"
  name                                 = "unzipeverything"
  resource_group_name                  = azurerm_resource_group.rg_sharedservices.name
  retention_in_days                    = 90
  workspace_id                         = azurerm_log_analytics_workspace.law_shared.id
}

resource "azurerm_virtual_network" "vnet_germanywestcentral_1" {
  address_space                  = ["172.16.0.0/16"]
  location                       = "germanywestcentral"
  name                           = "vnet-germanywestcentral-1"
  private_endpoint_vnet_policies = "Disabled"
  resource_group_name            = azurerm_resource_group.rg_sharedservices.name
  subnet = [{
    address_prefixes                              = ["172.16.0.0/24"]
    default_outbound_access_enabled               = false
    delegation                                    = []
    id                                            = null
    name                                          = "snet-germanywestcentral-1"
    private_endpoint_network_policies             = "Disabled"
    private_link_service_network_policies_enabled = true
    route_table_id                                = null
    security_group                                = null
    service_endpoint                              = []
    service_endpoint_policy_ids                   = []
  }]
}

resource "azurerm_network_security_group" "vm_shared_germany_win" {
  location            = "germanywestcentral"
  name                = "vm-shared-germany-win-nsg"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_virtual_network" "vnet_shared" {
  address_space                  = ["10.0.0.0/16"]
  location                       = "polandcentral"
  name                           = "vnet-shared"
  private_endpoint_vnet_policies = "Disabled"
  resource_group_name            = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_network_security_group" "vmsharednsg261" {
  location            = "australiaeast"
  name                = "vmsharednsg261"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_network_interface" "vm_shared_germany_linux" {
  accelerated_networking_enabled = true
  ip_forwarding_enabled          = false
  location                       = "australiaeast"
  name                           = "vm-shared-germany-linux885"
  resource_group_name            = azurerm_resource_group.rg_sharedservices.name
  ip_configuration {
    name                          = "ipconfig1"
    primary                       = true
    private_ip_address            = "172.16.0.4"
    private_ip_address_allocation = "Dynamic"
    private_ip_address_version    = "IPv4"
    public_ip_address_id          = azurerm_public_ip.vm_shared_germany_linux.id
    subnet_id                     = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/virtualNetworks/vnet-australiaeast-1/subnets/snet-australiaeast-1"
  }
}

resource "azurerm_service_plan" "unzipeverything" {
  location                        = "australiaeast"
  name                            = "UnzipEverythin-srv-nqwdm"
  os_type                         = "Windows"
  per_site_scaling_enabled        = false
  premium_plan_auto_scale_enabled = false
  resource_group_name             = azurerm_resource_group.rg_sharedservices.name
  sku_name                        = "Y1"
  zone_balancing_enabled          = false
}

resource "azurerm_application_insights" "appi_tenantlookup" {
  application_type                     = "web"
  daily_data_cap_in_gb                 = 100
  daily_data_cap_notifications_enabled = true
  force_customer_storage_for_profiler  = false
  internet_ingestion_enabled           = true
  internet_query_enabled               = true
  ip_masking_enabled                   = true
  local_authentication_enabled         = true
  location                             = "australiaeast"
  name                                 = "appi-tenantlookup"
  resource_group_name                  = azurerm_resource_group.rg_sharedservices.name
  retention_in_days                    = 90
  workspace_id                         = azurerm_log_analytics_workspace.law_shared.id
}

resource "azurerm_windows_virtual_machine" "vm_shared_germany_win" {
  admin_password                                         = random_password.vm.result
  admin_username                                         = "azureuser"
  allow_extension_operations                             = true
  automatic_updates_enabled                              = true
  bypass_platform_safety_checks_on_user_schedule_enabled = false
  computer_name                                          = "vm-shared-germa"
  disk_controller_type                                   = "NVMe"
  encryption_at_host_enabled                             = false
  extensions_time_budget                                 = "PT1H30M"
  hotpatching_enabled                                    = false
  license_type                                           = "Windows_Client"
  location                                               = "germanywestcentral"
  name                                                   = "vm-shared-germany-win"
  network_interface_ids                                  = [azurerm_network_interface.vm_shared_germany_win.id]
  patch_assessment_mode                                  = "ImageDefault"
  patch_mode                                             = "AutomaticByOS"
  priority                                               = "Regular"
  provision_vm_agent                                     = true
  resource_group_name                                    = azurerm_resource_group.rg_sharedservices.name
  secure_boot_enabled                                    = false
  size                                                   = "Standard_D8alds_v6"
  vtpm_enabled                                           = false
  zone                                                   = "1"
  additional_capabilities {
    hibernation_enabled = false
    ultra_ssd_enabled   = false
  }
  os_disk {
    caching                   = "ReadWrite"
    disk_size_gb              = 127
    name                      = "vm-shared-germany-win_OsDisk_1_96da6625262843f78bd1f3a6b2b91391"
    storage_account_type      = "Premium_LRS"
    write_accelerator_enabled = false
  }
  source_image_reference {
    offer     = "windows-11"
    publisher = "microsoftwindowsdesktop"
    sku       = "win11-25h2-ent"
    version   = "latest"
  }

  lifecycle {
    ignore_changes = [admin_password]
  }
}

resource "azurerm_windows_virtual_machine" "vm_shared" {
  admin_password                                         = random_password.vm.result
  admin_username                                         = "azureuser"
  allow_extension_operations                             = true
  automatic_updates_enabled                              = true
  bypass_platform_safety_checks_on_user_schedule_enabled = false
  computer_name                                          = "vm-shared"
  disk_controller_type                                   = "SCSI"
  encryption_at_host_enabled                             = false
  extensions_time_budget                                 = "PT1H30M"
  hotpatching_enabled                                    = false
  license_type                                           = "Windows_Client"
  location                                               = "australiaeast"
  name                                                   = "vm-shared"
  network_interface_ids                                  = [azurerm_network_interface.vm_shared.id]
  patch_assessment_mode                                  = "ImageDefault"
  patch_mode                                             = "AutomaticByOS"
  priority                                               = "Regular"
  provision_vm_agent                                     = true
  resource_group_name                                    = azurerm_resource_group.rg_sharedservices.name
  secure_boot_enabled                                    = true
  size                                                   = "Standard_D4ds_v4"
  vtpm_enabled                                           = true
  zone                                                   = "1"
  additional_capabilities {
    hibernation_enabled = false
    ultra_ssd_enabled   = false
  }
  os_disk {
    caching                   = "ReadWrite"
    disk_size_gb              = 256
    name                      = "vm-shared_OsDisk_1_28d38338cdf44b02ae27804ed38d249a"
    storage_account_type      = "Premium_LRS"
    write_accelerator_enabled = false
  }
  source_image_reference {
    offer     = "windows-11"
    publisher = "microsoftwindowsdesktop"
    sku       = "win11-25h2-ent"
    version   = "latest"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [admin_password]
  }
}

resource "azurerm_public_ip" "vm_shared_germany_win" {
  allocation_method       = "Static"
  ddos_protection_mode    = "VirtualNetworkInherited"
  idle_timeout_in_minutes = 4
  ip_version              = "IPv4"
  location                = "germanywestcentral"
  name                    = "vm-shared-germany-win-ip"
  resource_group_name     = azurerm_resource_group.rg_sharedservices.name
  sku                     = "Standard"
  sku_tier                = "Regional"
  zones                   = ["1"]
}

resource "azurerm_key_vault" "unzipeverything_kv_nqwdm" {
  access_policy = [{
    application_id          = ""
    certificate_permissions = []
    key_permissions         = []
    object_id               = "c031a236-1d4e-4ab5-98d0-eb640833e3a2"
    secret_permissions      = ["List", "Get"]
    storage_permissions     = []
    tenant_id               = "e1166daa-6cda-4ed4-9879-ffdf77c51cf5"
    }, {
    application_id          = ""
    certificate_permissions = ["Get", "List", "Update", "Create", "Import", "Delete", "Recover", "Backup", "Restore", "ManageContacts", "ManageIssuers", "GetIssuers", "ListIssuers", "SetIssuers", "DeleteIssuers", "Purge"]
    key_permissions         = ["Get", "List", "Update", "Create", "Import", "Delete", "Recover", "Backup", "Restore", "GetRotationPolicy", "SetRotationPolicy", "Rotate", "Encrypt", "Decrypt", "UnwrapKey", "WrapKey", "Verify", "Sign", "Purge", "Release"]
    object_id               = "0f1ddee7-7a14-46c3-9e83-57697b1d28eb"
    secret_permissions      = ["Get", "List", "Set", "Delete", "Recover", "Backup", "Restore", "Purge"]
    storage_permissions     = []
    tenant_id               = "e1166daa-6cda-4ed4-9879-ffdf77c51cf5"
  }]
  enabled_for_deployment          = true
  enabled_for_disk_encryption     = true
  enabled_for_template_deployment = true
  location                        = "australiaeast"
  name                            = "unzipeverything-kv-nqwdm"
  public_network_access_enabled   = true
  purge_protection_enabled        = false
  rbac_authorization_enabled      = false
  resource_group_name             = azurerm_resource_group.rg_sharedservices.name
  sku_name                        = "standard"
  soft_delete_retention_days      = 90
  tenant_id                       = "e1166daa-6cda-4ed4-9879-ffdf77c51cf5"
  network_acls {
    bypass         = "AzureServices"
    default_action = "Allow"
  }
}

resource "azurerm_managed_disk" "vm_shared_germany_linux" {
  create_option                     = "FromImage"
  disk_iops_read_write              = 120
  disk_mbps_read_write              = 25
  disk_size_gb                      = 30
  hyper_v_generation                = "V2"
  image_reference_id                = "/Subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/Providers/Microsoft.Compute/Locations/australiaeast/Publishers/debian/ArtifactTypes/VMImage/Offers/debian-13/Skus/13-gen2/Versions/0.20261001.2618"
  location                          = "australiaeast"
  name                              = "vm-shared-germany-linux_OsDisk_1_5d0ae1b3a2f9445e95025b0c01465bc5"
  network_access_policy             = "AllowAll"
  on_demand_bursting_enabled        = false
  optimized_frequent_attach_enabled = false
  os_type                           = "Linux"
  performance_plus_enabled          = false
  public_network_access_enabled     = true
  resource_group_name               = azurerm_resource_group.rg_sharedservices.name
  storage_account_type              = "Premium_LRS"
  tier                              = "P4"
  trusted_launch_enabled            = false
  zone                              = "1"
}

resource "azurerm_storage_account" "unzipeverythingstgnqwdm" {
  access_tier                       = "Hot"
  account_kind                      = "StorageV2"
  account_replication_type          = "LRS"
  account_tier                      = "Standard"
  allow_nested_items_to_be_public   = false
  cross_tenant_replication_enabled  = false
  default_to_oauth_authentication   = false
  dns_endpoint_type                 = "Standard"
  https_traffic_only_enabled        = false
  infrastructure_encryption_enabled = false
  is_hns_enabled                    = false
  large_file_share_enabled          = false
  local_user_enabled                = true
  location                          = "australiaeast"
  min_tls_version                   = "TLS1_2"
  name                              = "unzipeverythingstgnqwdm"
  nfsv3_enabled                     = false
  queue_encryption_key_type         = "Service"
  resource_group_name               = azurerm_resource_group.rg_sharedservices.name
  sftp_enabled                      = false
  shared_access_key_enabled         = true
  smb_oauth_enabled                 = false
  table_encryption_key_type         = "Service"
  tags = {
    displayName = "funStorageName"
  }
  blob_properties {
    change_feed_enabled      = false
    last_access_time_enabled = false
    versioning_enabled       = false
  }
  network_rules {
    bypass         = ["None"]
    default_action = "Allow"
  }
  share_properties {
    retention_policy {
      days = 7
    }
  }
}

resource "azurerm_public_ip" "vm_shared_germany_linux" {
  allocation_method       = "Static"
  ddos_protection_mode    = "VirtualNetworkInherited"
  idle_timeout_in_minutes = 4
  ip_version              = "IPv4"
  location                = "australiaeast"
  name                    = "vm-shared-germany-linux-ip"
  resource_group_name     = azurerm_resource_group.rg_sharedservices.name
  sku                     = "Standard"
  sku_tier                = "Regional"
  zones                   = ["1"]
}

resource "azurerm_bastion_host" "vm_shared_vnet_bastion" {
  copy_paste_enabled        = true
  file_copy_enabled         = false
  ip_connect_enabled        = false
  kerberos_enabled          = false
  location                  = "australiaeast"
  name                      = "vm-shared-vnet-bastion"
  resource_group_name       = azurerm_resource_group.rg_sharedservices.name
  scale_units               = 2
  session_recording_enabled = false
  shareable_link_enabled    = false
  sku                       = "Developer"
  tunneling_enabled         = false
  virtual_network_id        = azurerm_virtual_network.vm_shared.id
}

resource "azurerm_linux_virtual_machine" "vm_shared_germany_linux" {
  admin_username                                         = "azureuser"
  allow_extension_operations                             = true
  bypass_platform_safety_checks_on_user_schedule_enabled = false
  computer_name                                          = "vm-shared-germany-linux"
  disable_password_authentication                        = true
  disk_controller_type                                   = "NVMe"
  encryption_at_host_enabled                             = false
  extensions_time_budget                                 = "PT1H30M"
  location                                               = "australiaeast"
  name                                                   = "vm-shared-germany-linux"
  network_interface_ids                                  = [azurerm_network_interface.vm_shared_germany_linux.id]
  patch_assessment_mode                                  = "ImageDefault"
  patch_mode                                             = "ImageDefault"
  priority                                               = "Regular"
  provision_vm_agent                                     = true
  resource_group_name                                    = azurerm_resource_group.rg_sharedservices.name
  secure_boot_enabled                                    = false
  size                                                   = "Standard_D8alds_v7"
  vtpm_enabled                                           = false
  zone                                                   = "1"
  additional_capabilities {
    hibernation_enabled = false
    ultra_ssd_enabled   = false
  }
  admin_ssh_key {
    public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDEU2mXFElnWMhVk0A5TNuFPxJ2YRQG45qcJLDdGMlbjetvfm7yusHaCCWiniOJjbhUNgXYQy/fAKw52w1pEhy26W/56nv9Jp94+/5ww+/WURBPPPQIEb46wh6rW4D7eXKk2fdwj1b3KIQ5KoRN/eOICF5j26et0P24AX6P5qhyB9FwwR41T5uK6vIxMqN3hXwaGJmp6fqMpMTkpeKMlo3nzZbVAeYk56QljqZ28uXIccjjIzMaXjdziUIJLNzY2WMKuJ1feftXk/ihuA2gfdcZUFHjm4NGB7/ylOflXV36H72sgiVFaUjE3VG8GChTwO+orQcSoeTpZ/jqDpdvyrEVhWLoIflElqqCWY2/fNQqJEj9uaLkb9JI/6MJxj5s5WeW7Udr3/ypGzuuSIiUJ6APKG63lLR2WnYPNomltprDinnluQ+NTD8gf8jOQDK63mYMZiU+Z+aXO+6+Z6eE2azrIoDvwnd/dUFyTJfb75vREHpHR4AGDzjFkU3K8eXFlMU= generated-by-azure"
    username   = "azureuser"
  }
  os_disk {
    caching                   = "ReadWrite"
    disk_size_gb              = 30
    name                      = "vm-shared-germany-linux_OsDisk_1_5d0ae1b3a2f9445e95025b0c01465bc5"
    storage_account_type      = "Premium_LRS"
    write_accelerator_enabled = false
  }
  source_image_reference {
    offer     = "debian-13"
    publisher = "debian"
    sku       = "13-gen2"
    version   = "latest"
  }
}

resource "azurerm_storage_account" "wingetselfhost" {
  access_tier                       = "Hot"
  account_kind                      = "StorageV2"
  account_replication_type          = "LRS"
  account_tier                      = "Standard"
  allow_nested_items_to_be_public   = true
  cross_tenant_replication_enabled  = false
  default_to_oauth_authentication   = false
  dns_endpoint_type                 = "Standard"
  https_traffic_only_enabled        = true
  infrastructure_encryption_enabled = false
  is_hns_enabled                    = false
  large_file_share_enabled          = true
  local_user_enabled                = true
  location                          = "australiaeast"
  min_tls_version                   = "TLS1_2"
  name                              = "wingetselfhost"
  nfsv3_enabled                     = false
  public_network_access             = "Enabled"
  queue_encryption_key_type         = "Service"
  resource_group_name               = azurerm_resource_group.rg_sharedservices.name
  sftp_enabled                      = false
  shared_access_key_enabled         = true
  smb_oauth_enabled                 = false
  table_encryption_key_type         = "Service"
  blob_properties {
    change_feed_enabled      = false
    last_access_time_enabled = false
    versioning_enabled       = false
    container_delete_retention_policy {
      days = 7
    }
    delete_retention_policy {
      days                     = 7
      permanent_delete_enabled = false
    }
  }
  share_properties {
    retention_policy {
      days = 7
    }
  }
}

resource "azurerm_network_security_group" "vmsharednsg777" {
  location            = "australiaeast"
  name                = "vmsharednsg777"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_network_security_group" "vm_ctf_aucentral" {
  location            = "australiacentral"
  name                = "vm-ctf-aucentral-nsg"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_storage_account" "cloudshelltplant" {
  access_tier                       = "Hot"
  account_kind                      = "StorageV2"
  account_replication_type          = "LRS"
  account_tier                      = "Standard"
  allow_nested_items_to_be_public   = false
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
  name                              = "cloudshelltplant"
  nfsv3_enabled                     = false
  queue_encryption_key_type         = "Service"
  resource_group_name               = azurerm_resource_group.rg_sharedservices.name
  sftp_enabled                      = false
  shared_access_key_enabled         = true
  smb_oauth_enabled                 = false
  table_encryption_key_type         = "Service"
  tags = {
    ms-resource-usage = "azure-cloud-shell"
  }
  blob_properties {
    change_feed_enabled      = false
    last_access_time_enabled = false
    versioning_enabled       = false
  }
  network_rules {
    bypass         = ["None"]
    default_action = "Allow"
  }
  share_properties {
    retention_policy {
      days = 7
    }
  }
}

resource "azurerm_network_security_group" "vm_ctf" {
  location            = "australiaeast"
  name                = "vm-ctf-nsg"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_storage_account" "dropzonefstgnqwdm" {
  access_tier                       = "Hot"
  account_kind                      = "StorageV2"
  account_replication_type          = "LRS"
  account_tier                      = "Standard"
  allow_nested_items_to_be_public   = false
  cross_tenant_replication_enabled  = false
  default_to_oauth_authentication   = false
  dns_endpoint_type                 = "Standard"
  https_traffic_only_enabled        = false
  infrastructure_encryption_enabled = false
  is_hns_enabled                    = false
  large_file_share_enabled          = false
  local_user_enabled                = true
  location                          = "australiaeast"
  min_tls_version                   = "TLS1_2"
  name                              = "dropzonefstgnqwdm"
  nfsv3_enabled                     = false
  queue_encryption_key_type         = "Service"
  resource_group_name               = azurerm_resource_group.rg_sharedservices.name
  sftp_enabled                      = false
  shared_access_key_enabled         = true
  smb_oauth_enabled                 = false
  table_encryption_key_type         = "Service"
  tags = {
    displayName = "dropzonefstgnqwdm"
  }
  blob_properties {
    change_feed_enabled      = false
    last_access_time_enabled = false
    versioning_enabled       = false
  }
  network_rules {
    bypass         = ["None"]
    default_action = "Allow"
  }
  share_properties {
    retention_policy {
      days = 7
    }
  }
}

resource "azurerm_virtual_network" "vm_shared" {
  address_space                  = ["10.1.0.0/16"]
  location                       = "australiaeast"
  name                           = "vm-shared-vnet"
  private_endpoint_vnet_policies = "Disabled"
  resource_group_name            = azurerm_resource_group.rg_sharedservices.name
  subnet = [{
    address_prefixes                              = ["10.1.0.0/24"]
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

resource "azurerm_network_security_group" "vm_ctf_personal_aucentral" {
  location            = "australiacentral"
  name                = "vm-ctf-personal-aucentral-nsg"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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
    }, {
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "3389"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "RDP"
    priority                                   = 310
    protocol                                   = "Tcp"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "4444"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "shell"
    priority                                   = 320
    protocol                                   = "*"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
  }]
}

resource "azurerm_virtual_network" "vm_ctf_aucentral" {
  address_space                  = ["10.0.0.0/16"]
  location                       = "australiacentral"
  name                           = "vm-ctf-aucentral-vnet"
  private_endpoint_vnet_policies = "Disabled"
  resource_group_name            = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_network_interface" "vm_shared" {
  accelerated_networking_enabled = false
  ip_forwarding_enabled          = false
  location                       = "australiaeast"
  name                           = "vm-shared840"
  resource_group_name            = azurerm_resource_group.rg_sharedservices.name
  ip_configuration {
    name                          = "ipconfig1"
    primary                       = true
    private_ip_address            = "10.1.0.4"
    private_ip_address_allocation = "Dynamic"
    private_ip_address_version    = "IPv4"
    public_ip_address_id          = azurerm_public_ip.vm_shared.id
    subnet_id                     = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/virtualNetworks/vm-shared-vnet/subnets/default"
  }
}

resource "azurerm_network_security_group" "vm_shared" {
  location            = "australiaeast"
  name                = "vm-shared-nsg"
  resource_group_name = azurerm_resource_group.rg_sharedservices.name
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

resource "azurerm_managed_disk" "vm_shared_germany_win" {
  create_option                     = "FromImage"
  disk_iops_read_write              = 500
  disk_mbps_read_write              = 100
  disk_size_gb                      = 127
  hyper_v_generation                = "V2"
  image_reference_id                = "/Subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/Providers/Microsoft.Compute/Locations/GermanyWestCentral/Publishers/microsoftwindowsdesktop/ArtifactTypes/VMImage/Offers/windows-11/Skus/win11-25h2-ent/Versions/26200.9457.260913"
  location                          = "germanywestcentral"
  name                              = "vm-shared-germany-win_OsDisk_1_96da6625262843f78bd1f3a6b2b91391"
  network_access_policy             = "AllowAll"
  on_demand_bursting_enabled        = false
  optimized_frequent_attach_enabled = false
  os_type                           = "Windows"
  performance_plus_enabled          = false
  public_network_access_enabled     = true
  resource_group_name               = azurerm_resource_group.rg_sharedservices.name
  storage_account_type              = "Premium_LRS"
  tier                              = "P10"
  trusted_launch_enabled            = false
  zone                              = "1"
}

resource "azurerm_key_vault" "kv_shared_aue" {
  enabled_for_deployment          = false
  enabled_for_disk_encryption     = false
  enabled_for_template_deployment = false
  location                        = "australiaeast"
  name                            = "kv-shared-aue"
  public_network_access_enabled   = true
  purge_protection_enabled        = false
  rbac_authorization_enabled      = true
  resource_group_name             = azurerm_resource_group.rg_sharedservices.name
  sku_name                        = "premium"
  soft_delete_retention_days      = 30
  tenant_id                       = "e1166daa-6cda-4ed4-9879-ffdf77c51cf5"
  network_acls {
    bypass         = "None"
    default_action = "Allow"
  }
}

resource "azurerm_windows_function_app" "unzipeverything" {
  builtin_logging_enabled                  = true
  client_certificate_enabled               = false
  client_certificate_mode                  = "Required"
  content_share_force_disabled             = false
  enabled                                  = true
  end_to_end_tls_encryption_enabled        = false
  ftp_publish_basic_authentication_enabled = true
  functions_extension_version              = "~4"
  https_only                               = false
  location                                 = "australiaeast"
  name                                     = "unzipeverythingnqwdm"
  public_network_access_enabled            = true
  resource_group_name                      = azurerm_resource_group.rg_sharedservices.name
  service_plan_id                          = azurerm_service_plan.unzipeverything.id
  storage_account_name                     = "unzipeverythingstgnqwdm"
  storage_uses_managed_identity            = false
  tags = {
    "hidden-link: /app-insights-conn-string"         = azurerm_application_insights.unzipeverything.connection_string
    "hidden-link: /app-insights-instrumentation-key" = azurerm_application_insights.unzipeverything.instrumentation_key
    "hidden-link: /app-insights-resource-id"         = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/microsoft.insights/components/unzipeverything"
  }
  virtual_network_backup_restore_enabled         = false
  vnet_image_pull_enabled                        = false
  webdeploy_publish_basic_authentication_enabled = true
  auth_settings {
    enabled             = false
    token_store_enabled = false
  }
  identity {
    type = "SystemAssigned"
  }
  site_config {
    always_on                        = false
    app_scale_limit                  = 200
    default_documents                = ["Default.htm", "Default.html", "Default.asp", "index.htm", "index.html", "iisstart.htm", "default.aspx", "index.php"]
    ftps_state                       = "FtpsOnly"
    http2_enabled                    = false
    load_balancing_mode              = "LeastRequests"
    managed_pipeline_mode            = "Integrated"
    minimum_tls_version              = "1.2"
    remote_debugging_enabled         = false
    runtime_scale_monitoring_enabled = false
    scm_minimum_tls_version          = "1.2"
    scm_use_main_ip_restriction      = false
    use_32_bit_worker                = true
    vnet_route_all_enabled           = false
    websockets_enabled               = false
    worker_count                     = 1
    application_stack {
      dotnet_version = "v4.0"
    }
  }
  sticky_settings {
    app_setting_names = ["APPINSIGHTS_INSTRUMENTATIONKEY", "APPLICATIONINSIGHTS_CONNECTION_STRING ", "APPINSIGHTS_PROFILERFEATURE_VERSION", "APPINSIGHTS_SNAPSHOTFEATURE_VERSION", "ApplicationInsightsAgent_EXTENSION_VERSION", "XDT_MicrosoftApplicationInsights_BaseExtensions", "DiagnosticServices_EXTENSION_VERSION", "InstrumentationEngine_EXTENSION_VERSION", "SnapshotDebugger_EXTENSION_VERSION", "XDT_MicrosoftApplicationInsights_Mode", "XDT_MicrosoftApplicationInsights_PreemptSdk", "APPLICATIONINSIGHTS_CONFIGURATION_CONTENT", "XDT_MicrosoftApplicationInsightsJava", "XDT_MicrosoftApplicationInsights_NodeJS"]
  }

  lifecycle {
    ignore_changes = [app_settings]
  }
}

import {
  to = azurerm_managed_disk.vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/disks/vm-shared_OsDisk_1_28d38338cdf44b02ae27804ed38d249a"
}

import {
  to = azurerm_ssh_public_key.work
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/sshPublicKeys/work"
}

import {
  to = azurerm_network_security_group.vm_shared_germany_linux
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vm-shared-germany-linux-nsg"
}

import {
  to = azurerm_network_interface.vm_shared_germany_win
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkInterfaces/vm-shared-germany-win637"
}

import {
  to = azurerm_public_ip.vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/publicIPAddresses/vm-shared-ip"
}

import {
  to = azurerm_ssh_public_key.personal_payg
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/sshPublicKeys/personal-payg"
}

import {
  to = azurerm_log_analytics_workspace.law_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.OperationalInsights/workspaces/law-shared"
}

import {
  to = azurerm_network_security_group.vmsharednsg101
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vmsharednsg101"
}

import {
  to = azurerm_virtual_network.vnet_australiaeast_1
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/virtualNetworks/vnet-australiaeast-1"
}

import {
  to = azurerm_ssh_public_key.vm_shared_germany_linux_key
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/sshPublicKeys/vm-shared-germany-linux_key"
}

import {
  to = azurerm_network_security_group.vm_ctf_ecsc
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vm-ctf-ecsc-nsg"
}

import {
  to = azurerm_resource_group.rg_sharedservices
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices"
}

import {
  to = azurerm_application_insights.unzipeverything
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Insights/components/unzipeverything"
}

import {
  to = azurerm_virtual_network.vnet_germanywestcentral_1
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/virtualNetworks/vnet-germanywestcentral-1"
}

import {
  to = azurerm_network_security_group.vm_shared_germany_win
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vm-shared-germany-win-nsg"
}

import {
  to = azurerm_virtual_network.vnet_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/virtualNetworks/vnet-shared"
}

import {
  to = azurerm_network_security_group.vmsharednsg261
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vmsharednsg261"
}

import {
  to = azurerm_network_interface.vm_shared_germany_linux
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkInterfaces/vm-shared-germany-linux885"
}

import {
  to = azurerm_service_plan.unzipeverything
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Web/serverFarms/UnzipEverythin-srv-nqwdm"
}

import {
  to = azurerm_application_insights.appi_tenantlookup
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Insights/components/appi-tenantlookup"
}

import {
  to = azurerm_windows_virtual_machine.vm_shared_germany_win
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/virtualMachines/vm-shared-germany-win"
}

import {
  to = azurerm_windows_virtual_machine.vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/virtualMachines/vm-shared"
}

import {
  to = azurerm_public_ip.vm_shared_germany_win
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/publicIPAddresses/vm-shared-germany-win-ip"
}

import {
  to = azurerm_key_vault.unzipeverything_kv_nqwdm
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.KeyVault/vaults/unzipeverything-kv-nqwdm"
}

import {
  to = azurerm_managed_disk.vm_shared_germany_linux
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/disks/vm-shared-germany-linux_OsDisk_1_5d0ae1b3a2f9445e95025b0c01465bc5"
}

import {
  to = azurerm_storage_account.unzipeverythingstgnqwdm
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Storage/storageAccounts/unzipeverythingstgnqwdm"
}

import {
  to = azurerm_public_ip.vm_shared_germany_linux
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/publicIPAddresses/vm-shared-germany-linux-ip"
}

import {
  to = azurerm_bastion_host.vm_shared_vnet_bastion
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/bastionHosts/vm-shared-vnet-bastion"
}

import {
  to = azurerm_linux_virtual_machine.vm_shared_germany_linux
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/virtualMachines/vm-shared-germany-linux"
}

import {
  to = azurerm_storage_account.wingetselfhost
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Storage/storageAccounts/wingetselfhost"
}

import {
  to = azurerm_network_security_group.vmsharednsg777
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vmsharednsg777"
}

import {
  to = azurerm_network_security_group.vm_ctf_aucentral
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vm-ctf-aucentral-nsg"
}

import {
  to = azurerm_storage_account.cloudshelltplant
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Storage/storageAccounts/cloudshelltplant"
}

import {
  to = azurerm_network_security_group.vm_ctf
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vm-ctf-nsg"
}

import {
  to = azurerm_storage_account.dropzonefstgnqwdm
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Storage/storageAccounts/dropzonefstgnqwdm"
}

import {
  to = azurerm_virtual_network.vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/virtualNetworks/vm-shared-vnet"
}

import {
  to = azurerm_network_security_group.vm_ctf_personal_aucentral
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vm-ctf-personal-aucentral-nsg"
}

import {
  to = azurerm_virtual_network.vm_ctf_aucentral
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/virtualNetworks/vm-ctf-aucentral-vnet"
}

import {
  to = azurerm_network_interface.vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkInterfaces/vm-shared840"
}

import {
  to = azurerm_network_security_group.vm_shared
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Network/networkSecurityGroups/vm-shared-nsg"
}

import {
  to = azurerm_managed_disk.vm_shared_germany_win
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Compute/disks/vm-shared-germany-win_OsDisk_1_96da6625262843f78bd1f3a6b2b91391"
}

import {
  to = azurerm_key_vault.kv_shared_aue
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.KeyVault/vaults/kv-shared-aue"
}

import {
  to = azurerm_windows_function_app.unzipeverything
  id = "/subscriptions/8e8bbf73-03c1-44da-a079-6db5df3c079d/resourceGroups/rg-sharedservices/providers/Microsoft.Web/sites/unzipeverythingnqwdm"
}
