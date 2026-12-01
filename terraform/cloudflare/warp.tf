resource "cloudflare_zero_trust_device_default_profile" "default" {
  account_id                              = local.account_id
  allow_mode_switch                       = false
  allow_updates                           = false
  allowed_to_leave                        = true
  auto_connect                            = 0
  captive_portal                          = 180
  disable_auto_fallback                   = false
  enable_device_credential_authentication = false
  exclude_office_ips                      = false
  include = [
    {
      address     = "192.168.1.128/26"
      description = "cluster-1 tunnel, minus the WARP beacon"
    },
    {
      address     = "192.168.1.192/30"
      description = "cluster-1 tunnel, minus the WARP beacon"
    },
    {
      address     = "192.168.1.196/31"
      description = "cluster-1 tunnel, minus the WARP beacon"
    },
    {
      address     = "192.168.1.198/32"
      description = "cluster-1 tunnel, minus the WARP beacon"
    },
    {
      address     = "192.168.1.200/29"
      description = "cluster-1 tunnel, minus the WARP beacon"
    },
    {
      address     = "192.168.1.208/28"
      description = "cluster-1 tunnel, minus the WARP beacon"
    },
    {
      address     = "192.168.1.224/27"
      description = "cluster-1 tunnel, minus the WARP beacon"
    },
  ]
  register_interface_ip_with_dns = true
  sccm_vpn_boundary_support      = false
  service_mode_v2 = {
    mode = "warp"
  }
  switch_locked        = false
  uninstall_protection = false
}

resource "cloudflare_zero_trust_device_custom_profile" "home" {
  account_id                              = local.account_id
  allow_mode_switch                       = false
  allow_updates                           = false
  allowed_to_leave                        = true
  auto_connect                            = 0
  captive_portal                          = 180
  description                             = "On the home LAN, reach local services directly"
  disable_auto_fallback                   = false
  enable_device_credential_authentication = false
  enabled                                 = true
  exclude = [
    {
      address = "10.0.0.0/8"
    },
    {
      address = "100.64.0.0/10"
    },
    {
      address     = "169.254.0.0/16"
      description = "DHCP Unspecified"
    },
    {
      address = "172.16.0.0/12"
    },
    {
      address = "192.0.0.0/24"
    },
    {
      address = "192.168.0.0/16"
    },
    {
      address = "224.0.0.0/24"
    },
    {
      address = "240.0.0.0/4"
    },
    {
      address     = "255.255.255.255/32"
      description = "DHCP Broadcast"
    },
    {
      address     = "fe80::/10"
      description = "IPv6 Link Local"
    },
    {
      address = "fd00::/8"
    },
    {
      address = "ff01::/16"
    },
    {
      address = "ff02::/16"
    },
    {
      address = "ff03::/16"
    },
    {
      address = "ff04::/16"
    },
    {
      address = "ff05::/16"
    },
  ]
  exclude_office_ips             = false
  match                          = "network == \"home\""
  name                           = "home"
  precedence                     = 100
  profile_type                   = "warp"
  register_interface_ip_with_dns = true
  sccm_vpn_boundary_support      = false
  service_mode_v2 = {
    mode = "1dot1"
  }
  switch_locked        = false
  uninstall_protection = false
}

resource "cloudflare_zero_trust_device_managed_networks" "home" {
  account_id = local.account_id
  config = {
    sha256       = "7d3df2a521f2be6cdf4fca65f68f8c1910a335495145d68e76d5e96d2b4f0867"
    tls_sockaddr = "192.168.1.199:443"
  }
  name = "home"
  type = "tls"
}

resource "cloudflare_zero_trust_dns_location" "home" {
  account_id             = local.account_id
  client_default         = true
  dns64_enabled          = false
  dns_destination_ips_id = "0e4a32c6-6fb8-4858-9296-98f51631e8e6"
  ecs_support            = false
  max_ttl = {
    mode = "inherit"
  }
  name = "Home"
  networks = [
    {
      network = "159.196.168.8/32"
    },
  ]
}

resource "cloudflare_zero_trust_tunnel_cloudflared_route" "lan" {
  account_id         = local.account_id
  network            = "192.168.1.128/25"
  tunnel_id          = "28a32c52-7cae-4901-8f84-0c72d10e8fd5"
  virtual_network_id = "bef5296e-4e7c-4d4c-a491-4b479591c02f"
}

import {
  to = cloudflare_zero_trust_device_default_profile.default
  id = "20e0944718a914755e926a8ac51178d7"
}

import {
  to = cloudflare_zero_trust_device_custom_profile.home
  id = "20e0944718a914755e926a8ac51178d7/791d9ade-bc4e-49f8-b22a-e9109b80e847"
}

import {
  to = cloudflare_zero_trust_device_managed_networks.home
  id = "20e0944718a914755e926a8ac51178d7/5f26e772-3cbd-477d-807f-7b22bfd45681"
}

import {
  to = cloudflare_zero_trust_dns_location.home
  id = "20e0944718a914755e926a8ac51178d7/8b31ed52569143fda2915c12a5b0063f"
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared_route.lan
  id = "20e0944718a914755e926a8ac51178d7/198a5f28-1bda-444f-80b3-6da10f0e51ca"
}
