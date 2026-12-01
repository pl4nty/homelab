resource "cloudflare_account_token" "cloudflare_gateway" {
  account_id = local.account_id
  name       = "https://github.com/pl4nty/homelab/blob/main/kubernetes/base/cloudflare-gateway/cloudflare.sops.yaml"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "c07321b023e944ff818fec44d8203567" # Cloudflare Tunnel Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${local.account_id}" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "4755a26eedb94da69e1066d98aa820be" # DNS Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${local.account_id}" = {
          "com.cloudflare.api.account.zone.*" = "*"
        }
      })
    },
  ]
  status = "active"
}

resource "cloudflare_account_token" "winget_extras" {
  account_id = local.account_id
  name       = "https://github.com/pl4nty/winget-extras"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "0ac90a90249747bca6b047d97f0803e9" # Zone Transform Rules Write
        },
        {
          id = "e17beae8b8cb423a99b1730f21238bed" # Cache Purge
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.${cloudflare_zone.com_au.id}" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "2efd5506f9c8494dacb1fa10a3e7d5b6" # Workers R2 Storage Bucket Item Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.edge.r2.bucket.20e0944718a914755e926a8ac51178d7_default_winget-extras" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "e2e_localtest" {
  name = "cloudflare-e2e-localtest"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "c07321b023e944ff818fec44d8203567" # Cloudflare Tunnel Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.*" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "4755a26eedb94da69e1066d98aa820be" # DNS Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "uptimeflare_runtime" {
  name = "uptimeflare-runtime"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "82e64a83756745bbbb1c9c2701bf816b" # DNS Read
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "backup" {
  name = "backup"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "82e64a83756745bbbb1c9c2701bf816b" # DNS Read
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "external_dns" {
  name = "homelab-external-dns"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "4755a26eedb94da69e1066d98aa820be" # DNS Write
        },
        {
          id = "c8fed203ed3043cba015a93ad1616f1f" # Zone Read
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "homelab" {
  name = "pl4nty/homelab"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "00ec19a0d4fa4e4aae23b50bf04c0630" # Cloudflare CDS Compute Account Read
        },
        {
          id = "01aab63d6e064d7a8160339985d2db19" # AI Search Read
        },
        {
          id = "0224cdb141684f0f9760ed0be83b6766" # Tag Write
        },
        {
          id = "02b71f12bb0748e9af8126494e181342" # Magic Firewall Read
        },
        {
          id = "037b9e348b3b42d4b46ea2fcb1cfb3e7" # Cloudflare One Connector: cloudflared Write
        },
        {
          id = "041d31cb33014bc4b9137077d8db4f71" # Field Extractors Write
        },
        {
          id = "04e557c45f60434c88a23b9f7c8169af" # DLS: Read
        },
        {
          id = "050531528b044d58bbb71666fef7c07c" # Page Shield Read
        },
        {
          id = "05880cd1bdc24d8bae0be2136972816b" # Workers Tail Read
        },
        {
          id = "05a2a65760a546439ed29762b163cece" # Account API Gateway Read
        },
        {
          id = "07cf1c1952a84b13b2cd542f3d2f29ab" # Cloudflare One Connectors Read
        },
        {
          id = "07f91e3e32b647ffae0178d884f23ee0" # Zero Trust Resilience Read
        },
        {
          id = "08e61dabe81a422dab0dea6fdef1a98a" # Access: Custom Pages Read
        },
        {
          id = "0974adb35b73411a84ebcc8e91cc29eb" # Access: Keys Read
        },
        {
          id = "09b2857d1c31407795e75e3fed8617a1" # D1 Write
        },
        {
          id = "09c77baecb6341a2b1ca2c62b658d290" # Magic Network Monitoring Config Write
        },
        {
          id = "0a50f569ebae4364a205dfc3137dbc5f" # K2 Config Write
        },
        {
          id = "0b7793327a1a417681e4d49ee233e184" # OAuth Client Read
        },
        {
          id = "0bc09a3cd4b54605990df4e307f138e1" # Magic Transit Write
        },
        {
          id = "0caa90c9b186447397c8b00358d34a76" # DDoS Botnet Feed Write
        },
        {
          id = "0cf6473ad41449e7b7b743d14fc20c60" # Images Read
        },
        {
          id = "0f4841f80adb4bada5a09493300e7f8d" # Access: Device Posture Read
        },
        {
          id = "120f843a9c074f399b830e542e5616b8" # Trust and Safety Write
        },
        {
          id = "136d0be1ddc64eaf8516fa6994abfad4" # Registrar Domains Admin
        },
        {
          id = "14b9cf2f410f4c0c9a16bb10a81c0e0b" # Pipelines Read
        },
        {
          id = "14fb1ba9b3924f91bd8e1a256d0a42f5" # Access: Organizations Revoke
        },
        {
          id = "151803815e4f47de854c2fb7f8284d57" # Agents Gateway Read
        },
        {
          id = "15e7cd45787d49cc876260fd61b1ec3d" # Network Quality Write
        },
        {
          id = "1799edaae5db489294430e20d9b519e0" # Vectorize Read
        },
        {
          id = "17fc856c4ebe49d4bb70f8e4744398cf" # Magic WAN Read
        },
        {
          id = "18555e39c5ba40d284dde87eda845a90" # Disable ESC Write
        },
        {
          id = "188050337e3b4ede82ccf6fb9c2e5849" # Account Security Insights Partner Integrations Read
        },
        {
          id = "18ac4526dc844013a799d8406a0ebb12" # Tag Read
        },
        {
          id = "192192df92ee43ac90f2aeeffce67e35" # D1 Read
        },
        {
          id = "1982acf44b5d462ca473fefc753f1809" # Observability Write
        },
        {
          id = "1a71c399035b4950a1bd1466bbe4f420" # Workers Scripts Read
        },
        {
          id = "1af1fa2adc104452b74a9a3364202f20" # Account Settings Write
        },
        {
          id = "1cd960c063a0448481343372c963d8c7" # Cloudflare One Connector: WARP Read
        },
        {
          id = "1d80f6f165ea47f2b55d4a393fd697de" # SSO Connector Read
        },
        {
          id = "1d9f8b86d5d84ce497fc64a620be96e5" # Account Abuse Protection PII Read
        },
        {
          id = "1e13c5124ca64b72b1969a67e8829049" # Access: Apps and Policies Write
        },
        {
          id = "212c9ff247b9406d990c017482afb3a5" # IOT Read
        },
        {
          id = "234108c786084936a381bb19b7f4ea65" # Auto Rag Write Run Engine
        },
        {
          id = "235eac9bb64942b49cb805cc851cb000" # Select Configuration Write
        },
        {
          id = "23b43337688744f7b87905848733e335" # Field Extractors Read
        },
        {
          id = "26bc23f853634eb4bff59983b9064fde" # Access: Organizations, Identity Providers, and Groups Read
        },
        {
          id = "26ce6c7d18a346528e7b905d5e269866" # Cloudchamber Write
        },
        {
          id = "27beb7f8333b41e2b946f0e23cd8091e" # IP Prefixes: Read
        },
        {
          id = "29c629fb7b5e4c408ca0f7b545724fcc" # Workers Observability Telemetry Write
        },
        {
          id = "29d3afbfd4054af9accdd1118815ed05" # Access: Mutual TLS Certificates Write
        },
        {
          id = "29eefa0805f94fdfae2b058b5b52f319" # Disable ESC Read
        },
        {
          id = "2a400bcb29154daab509fe07e3facab0" # URL Scanner Write
        },
        {
          id = "2ae23e4939d54074b7d252d27ce75a77" # IP Prefixes: BGP On Demand Write
        },
        {
          id = "2d5b4b1f6c89487bb7184c2c1dcd3bf1" # Email Sending Read
        },
        {
          id = "2dd44e425a914fb98f8d1ddbbcd66915" # Access: Apps Read
        },
        {
          id = "2e095cf436e2455fa62c9a9c2e18c478" # Workers CI Write
        },
        {
          id = "2e0d8adc461d4cf78651efa2dfbb237c" # Registrar Sandbox Domains Read
        },
        {
          id = "2edbf20661fd4661b0fe10e9e12f485c" # Account Rule Lists Write
        },
        {
          id = "2f912625599b434a8df3e4e02d64c7b4" # MoQ Write
        },
        {
          id = "2fc1072ee6b743828db668fcb3f9dee7" # Access: Device Posture Write
        },
        {
          id = "3142a1c737b1429491c8d419a3a1192d" # Cloud Workload Security Write
        },
        {
          id = "31c1f5a4efb2413d9684b22790180dc1" # Messaging Edit
        },
        {
          id = "3517fad527464d8bbba2c2a9a6eefaa9" # Workers Content Read-Only
        },
        {
          id = "366f57075ffc42689627bcf8242a1b6d" # Queues Write
        },
        {
          id = "374b03fa229f4eb6b011bb1cd7f235ee" # Browser Run Read
        },
        {
          id = "384a77ea7c2e47d898715dc6a064f3f4" # AI Search Write
        },
        {
          id = "38b7f891b5544f11a9598417b683f443" # Custom Dashboards Write
        },
        {
          id = "3a46c728a0a040d5a65cd8e2f3bc6935" # Magic Firewall Packet Captures - Read PCAPs API
        },
        {
          id = "3a6cae593f454607a4db52e67a45b19f" # K2 Consume
        },
        {
          id = "3b376e0aa52c41cbb6afc9cab945afa8" # Cloudflare DEX Read
        },
        {
          id = "3d85e9514f944bb4912c5871d92e5af5" # Magic Network Monitoring Config Read
        },
        {
          id = "3e4e20ee40b9475dae22201c468fdb70" # Account Waiting Rooms Read
        },
        {
          id = "3f376c8e6f764a938b848bd01c8995c4" # Zero Trust Read
        },
        {
          id = "419ec42810af4659ade77716dbe47bc6" # Load Balancers Account Write
        },
        {
          id = "429a068902904c5a9ed9fc267c67da9a" # Mass URL Redirects Read
        },
        {
          id = "42ef6300d09f4177b9b2ca522c418847" # Observability Read
        },
        {
          id = "42fae5a23ce84d7a896ac12ef509dafa" # MoQ Read
        },
        {
          id = "440e6958bcc947329f8d56328d7322ce" # Page Shield
        },
        {
          id = "45db74139a62490b9b60eb7c4f34994b" # Workers R2 Data Catalog Read
        },
        {
          id = "4657621393f94f83b8ef94adba382e48" # L4 DDoS Managed Ruleset Read
        },
        {
          id = "4736c02a9f224c8196ae5b127beae78c" # HTTP Applications Write
        },
        {
          id = "477938ebf30f4bc781d5cb94a8710606" # Audit Logs Read
        },
        {
          id = "47b72b140c694f90bfcd21b7da1e8a06" # K2 Produce
        },
        {
          id = "47b936e2027140c0a474cac8887b8c29" # CF Agents Read
        },
        {
          id = "498908ea4bf740ad9e81e1449c7f110e" # Websearch Write
        },
        {
          id = "4b881829a08043ae9cd371901e74f8b0" # Websearch Read
        },
        {
          id = "4d62ccf834df44808bc9283d65c4e4e9" # Hyperdrive Read
        },
        {
          id = "4dc8917b4b40457d88d3035d5dadb054" # AI Gateway Read
        },
        {
          id = "4e5fd8ac327b4a358e48c66fcbeb856d" # Access: Custom Pages Write
        },
        {
          id = "4ea7d6421801452dbf07cef853a5ef39" # Magic Firewall Packet Captures - Write PCAPs API
        },
        {
          id = "4eeea447c0b34f34b33b2481f4187e7e" # Email Routing Account Rules Read
        },
        {
          id = "4f1071168de8466e9808de86febfc516" # Account Rule Lists Read
        },
        {
          id = "4f1276d1e7e34c32a5012bbe02ece86d" # Cloudflare One Networks Read
        },
        {
          id = "4f3196a5c95747b6ad82e34e1d0a694f" # Access: Mutual TLS Certificates Read
        },
        {
          id = "50fc2f43318f40e4855a35d8de5bf643" # OAuth Client Write
        },
        {
          id = "51cceea6f2d048deab6c6e7afa734727" # Flagship Evaluate
        },
        {
          id = "521a41dc78f94eaba5e643528846cb7b" # Flagship Write
        },
        {
          id = "5272e56105d04b5897466995b9bd4643" # Email Routing Addresses Read
        },
        {
          id = "5286f5b44cba457fa75b22f94716b8dd" # Access: SAML Certificates Write
        },
        {
          id = "5541aee5804a4850aa6d77351cc4a610" # Access: Identity Providers Write
        },
        {
          id = "5606e7405dc542949d949d59993d321f" # Pipelines Send
        },
        {
          id = "56907406c3d548ed902070ec4df0e328" # Account Rulesets Write
        },
        {
          id = "56b2af4817c84ad99187911dc3986c23" # Account WAF Read
        },
        {
          id = "58abbad6d2ce40abb2594fbe932a2e0e" # Rule Policies Read
        },
        {
          id = "59059f0c977b44f8b1c18e0aaf91c369" # Load Balancers Account Read
        },
        {
          id = "595409c54a24444b80a495620b2d614c" # Select Configuration Read
        },
        {
          id = "5b1d209212064a84aae4fb68e3908333" # Agent Memory Write
        },
        {
          id = "5b5c774a5d174ca88d046c8889648b3f" # Cloudflare One Connector: WARP Write
        },
        {
          id = "5b7aedd821a548b9bf5a2acabbce98c7" # DNS View Write
        },
        {
          id = "5bc3f8b21c554832afc660159ab75fa4" # Account API Tokens Write
        },
        {
          id = "5d613a610b294788a29572aaac2f254d" # URL Scanner Read
        },
        {
          id = "5d78fd7895974fd0bdbbbb079482721b" # Turnstile Sites Read
        },
        {
          id = "5df633d6b41c42bcaf5b4a62b9d14b64" # Email Sending Write
        },
        {
          id = "5e33b7d77788455c9fdf18cbd38ee5a0" # Secrets Store Read
        },
        {
          id = "5e5d3e8efeec49f3afb67bafecbcd511" # Account API Gateway
        },
        {
          id = "5f48a472240a4b489a21d43bd19a06e1" # DNS Firewall Read
        },
        {
          id = "618ec6c64a3a42f8b08bdcb147ded4e4" # Images Write
        },
        {
          id = "61ddc58f1da14f95b33b41213360cbeb" # Rule Policies Write
        },
        {
          id = "64156ba5be47441096c83c7fc17c488b" # Vectorize Write
        },
        {
          id = "644535f4ed854494a59cb289d634b257" # AI Gateway Run
        },
        {
          id = "65ec50cbde3d4c838bbe7500024d5745" # Cloudchamber Read
        },
        {
          id = "66c1ed49f4ed46098b75696a6d4ee3c9" # Workers Observability Read
        },
        {
          id = "677767156f294485b497a8f103172e7d" # Cloudforce One Write
        },
        {
          id = "686ab9a8b3854f25a1474f302d14b68d" # Calls Read
        },
        {
          id = "6a315a56f18441e59ed03352369ae956" # Logs Read
        },
        {
          id = "6b60a5a87cae475da7e76e77e4209dd5" # HTTP Applications Read
        },
        {
          id = "6c80e02421494afc9ae14414ed442632" # Billing Write
        },
        {
          id = "6c8a3737f07f46369c1ea1f22138daaf" # AI Gateway Write
        },
        {
          id = "6c9d1cfcfc6840a987d1b5bfb880a841" # Access: Apps and Policies Revoke
        },
        {
          id = "6d23f290472f4e6fad5c4398c057c356" # Access: Policy Test Write
        },
        {
          id = "6d7d15b1d1404e22ac442de7061d02a6" # Account Custom Asset Write
        },
        {
          id = "6ea8c8cf5ec54b5e9dbde5cdb4905e64" # Cloudflare One Connector Monitoring: cloudflared
        },
        {
          id = "6ffe7f4299db4d4cb54f64e0eb12a456" # Address Maps Write
        },
        {
          id = "7121a0c7e9ed46e3829f9cca2bb572aa" # Access: Organizations, Identity Providers, and Groups Revoke
        },
        {
          id = "714f9c13a5684c2885a793f5edb36f59" # Stream Write
        },
        {
          id = "71b0df4c5b6c4d3196f4428d7a6580ea" # Artifacts Read
        },
        {
          id = "721b2f51fba74871bd361de65aeb7e03" # Hyperdrive Write
        },
        {
          id = "755c05aa014b4f9ab263aa80b8167bd8" # Turnstile Sites Write
        },
        {
          id = "76ade66d66184468b2ae2c037e995ac4" # Fraud Events Write
        },
        {
          id = "77efc2c0724d4c4eb94bfd9656247130" # Connectivity Directory Admin
        },
        {
          id = "796da9664bba4f03b2fc934b5ee86091" # Access: SAML Certificates Read
        },
        {
          id = "7a3629ac278d41adbfac30094a94f778" # Access: Users Read
        },
        {
          id = "7a4c3574054a4d0ba7c692893ba8bdd4" # L4 DDoS Managed Ruleset Write
        },
        {
          id = "7c81856725af47ce89a790d5fb36f362" # Constellation Write
        },
        {
          id = "7cf72faf220841aabcfdfab81c43c4f6" # Billing Read
        },
        {
          id = "7e252e992042421c8f2cdef3ada208c9" # DLS: Write
        },
        {
          id = "7ea222f6d5064cfa89ea366d7c1fee89" # Access: Apps and Policies Read
        },
        {
          id = "7fb8d27511b34d02994d005b520b679f" # Auto Rag Write
        },
        {
          id = "82748b814dcd46b9b3e66b8151ba5e95" # Agents Gateway Run
        },
        {
          id = "82c075da3f4647a2a03becd0fe240f8a" # Workers Observability Write
        },
        {
          id = "839a02e413024d06a4e7d8c56d4470d7" # Websearch Run
        },
        {
          id = "8403be883cd24643a746fba96c37ec0b" # Hyperdrive PlanetScale Setup
        },
        {
          id = "84a7755d54c646ca87cd50682a34bf7c" # Queues Read
        },
        {
          id = "84b9a6a947474555aeb43a82300ce145" # Access: Policies Read
        },
        {
          id = "865ebd55bc6d4b109de6813eccfefd13" # IOT Write
        },
        {
          id = "872b99515f8c4dcfbeeab17659cb6711" # Account Security Insights Partner Integrations Write
        },
        {
          id = "8764961c1edb4274be129d630b0b2671" # Connectivity Directory Read
        },
        {
          id = "8a9d35a7c8504208ad5c3e8d58e6162d" # Account Custom Pages Write
        },
        {
          id = "8b47d2786a534c08a1f94ee8f9f599ef" # Workers KV Storage Read
        },
        {
          id = "8bd1dac84d3d43e7bfb43145f010a15c" # Magic Firewall Write
        },
        {
          id = "8d28297797f24fb8a0c332fe0866ec89" # Pages Write
        },
        {
          id = "8e6ed1ef6e864ad0ae477ceffa5aa5eb" # Magic Network Monitoring Admin
        },
        {
          id = "901ca5e292584c6aa1b4cdb39248bb07" # SSO Connector Write
        },
        {
          id = "910b6ecca1c5411bb894e787362d1312" # Pubsub Configuration Write
        },
        {
          id = "9159aeca78b949818ec1556aa42ffd2e" # K2 Config Read
        },
        {
          id = "91f7ce32fa614d73b7e1fc8f0e78582b" # Access: Service Tokens Read
        },
        {
          id = "92209474242d459690e2cdb1985eaa6c" # Intel Write
        },
        {
          id = "92b8234e99f64e05bbbc59e1dc0f76b6" # IP Prefixes: Write
        },
        {
          id = "92c8dcd551cc42a6a57a54e8f8d3f3e3" # Cloudflare DEX Write
        },
        {
          id = "95d69e8d6d5144bfb0923667355d9f11" # DNS View Read
        },
        {
          id = "95fa65ba51fd49c4a6ac4c8c78ebac93" # Connectivity Directory Bind
        },
        {
          id = "96163bd1b0784f62b3e44ed8c2ab1eb6" # Logs Write
        },
        {
          id = "967ecf860a244dd1911a0331a0af582a" # Magic Transit Read
        },
        {
          id = "969eb865330a4d68b215b0cc8fba64ea" # Access: Apps Revoke
        },
        {
          id = "98d78cd2433d4c3687191bc0244ef948" # Workers Admin
        },
        {
          id = "9903141175024a20a4aced2a7cbf6a2c" # Network Quality Read
        },
        {
          id = "99ff99e4e30247a99d3777a8c4c18541" # Access: SSH Auditing Read
        },
        {
          id = "9ade9cfc8f8949bcb2371be2f0ec8db1" # China Network Steering Read
        },
        {
          id = "9bb90620717647a39679e1d951f140d6" # Registrar Domains Read
        },
        {
          id = "9bf884ba0de445dab37ea4a3e1a2c9f1" # Cloudflare CDS Compute Account Write
        },
        {
          id = "9c35051ed89842839a637f81448d8c7c" # Access: Identity Providers Read
        },
        {
          id = "9d24387c6e8544e2bc4024a03991339f" # Load Balancing: Monitors and Pools Read
        },
        {
          id = "9e5a9912439940fca5898b5b8dc6d1a5" # Cloud Email Security: Read
        },
        {
          id = "9e9b428a0bcd46fd80e580b46a69963c" # AI Search Index Engine
        },
        {
          id = "a1a6298e52584c8fb6313760a30c681e" # Zero Trust: Seats Write
        },
        {
          id = "a1a7389ba7e441dba95852e10970fcc3" # Magic WAN Write
        },
        {
          id = "a1c0fec57cf94af79479a6d827fa518c" # Access: Service Tokens Write
        },
        {
          id = "a3567c13e074447fb101babac3463566" # Cloud Email Security: Write
        },
        {
          id = "a416acf9ef5a4af19fb11ed3b96b1fe6" # Account Firewall Access Rules Write
        },
        {
          id = "a649bfc3532148768b854e294a544425" # Registrar Sandbox Domains Admin
        },
        {
          id = "a7030c9c98d544e092d8b099fabb1f06" # Cloudflare One Connectors Write
        },
        {
          id = "a7a233f9604845c787d4c8c39ac09c21" # Account: SSL and Certificates Read
        },
        {
          id = "a92d2450e05d4e7bb7d0a64968f83d11" # Workers AI Read
        },
        {
          id = "a9846a16265d4c9aa9729043886269fd" # Fraud Feedback Read
        },
        {
          id = "a9a99455bf3245f6a5a244f909d74830" # Transform Rules Read
        },
        {
          id = "abe78e2276664f4db588c1f675a77486" # Mass URL Redirects Write
        },
        {
          id = "abe9cecdf3234d5da2a8d7a6adc9aebf" # Access: Groups Read
        },
        {
          id = "ad7a6f88896d498f98eb30592abfbbf4" # Access: Apps Write
        },
        {
          id = "ad99c5ae555e45c4bef5bdf2678388ba" # Workers CI Read
        },
        {
          id = "adc8fa2bc6124928a8b3314dc63a1235" # Secrets Store Write
        },
        {
          id = "adddda876faa4a0590f1b23a038976e4" # Browser Run Write
        },
        {
          id = "ae16e88bc7814753a1894c7ce187ab72" # Transform Rules Write
        },
        {
          id = "aed5acd922ae4fa68560cf0094e3e517" # Access: Organizations Write
        },
        {
          id = "af1c363c35ba45b9a8c682ae50eb3f99" # DDoS Protection Read
        },
        {
          id = "b0568182c2d546f998c2ea17999e3334" # Realtime Read
        },
        {
          id = "b05b28e839c54467a7d6cba5d3abb5a3" # Access: Audit Logs Read
        },
        {
          id = "b219cc392cc843cfab473cf3abd06c5b" # Access: Organizations Read
        },
        {
          id = "b33f02c6f7284e05a6f20741c0bb0567" # Zero Trust Write
        },
        {
          id = "b4992e1108244f5d8bfbd5744320c2e1" # Workers R2 Storage Read
        },
        {
          id = "b711942448db4b0aace44d1312f9fdb0" # Calls Write
        },
        {
          id = "b714141b1e1941cebb38c017036262a6" # Email Routing Suppressions Write
        },
        {
          id = "b84a912ebb4a418888fec65f65c8ff3b" # MCP Portals Read
        },
        {
          id = "b89a480218d04ceb98b4fe57ca29dc1f" # Account Analytics Read
        },
        {
          id = "b8b7514ce5364cd8ac0455f3eb16eb5f" # Access: Policy Test Read
        },
        {
          id = "b9588b65fdc04d5f9170816e2fef96e2" # Resource Library Read
        },
        {
          id = "b9ed086b20864ad89c5aac24cdd02365" # CASB Write
        },
        {
          id = "ba6ce7d23a9544ccad0816691ba38e21" # Realtime Admin
        },
        {
          id = "ba9adcdbea5940dd84aa692e77e8eaf6" # Account Custom Error Rules Write
        },
        {
          id = "bacc64e0f6c34fc0883a1223f938a104" # Workers AI Write
        },
        {
          id = "bc783549a3a741aaa10556faf8b485bb" # Access: SCIM Population Write
        },
        {
          id = "bdbcd690c763475a985e8641dddc09f7" # Workers Containers Write
        },
        {
          id = "bf7481a1826f439697cb59a20b22293e" # Workers R2 Storage Write
        },
        {
          id = "bfe0d8686a584fa680f4c53b5eb0de6d" # Access: Organizations, Identity Providers, and Groups Write
        },
        {
          id = "c07321b023e944ff818fec44d8203567" # Cloudflare Tunnel Write
        },
        {
          id = "c1968d31028d4239976ec3bc4750bbf6" # Cloudflare One Connector: cloudflared Read
        },
        {
          id = "c1fde68c7bcc44588cbb6ddbc16d6480" # Account Settings Read
        },
        {
          id = "c3c847c5802d4ce3ba00e3e97b3c8555" # Notifications Write
        },
        {
          id = "c549844593894d73b03ed3c17b2af00c" # Account Custom Error Rules Read
        },
        {
          id = "c555ff8502d24839a02d9d5a2e24d01f" # Trust API Assessments Write
        },
        {
          id = "c57ea647ef654b47bc8944fa739b570d" # Account Custom Pages Read
        },
        {
          id = "c5bac3bbefb34feca30204c8d082c444" # Fraud Feedback Write
        },
        {
          id = "c6f6338ceae545d0b90daaa1fed855e6" # China Network Steering Write
        },
        {
          id = "c6f97eeee13345db8cc00af0953a42de" # Integration Write
        },
        {
          id = "cb142f7fbc3540f0bade0cbe75f606dc" # CF Agents Write
        },
        {
          id = "cc00ebddebca4b8399607562a78df084" # Zero Trust Resilience Write
        },
        {
          id = "cde8c82463b6414ca06e46b9633f52a6" # Account WAF Write
        },
        {
          id = "ce18edbdcebf465e9d6d1d2fc80ffd42" # Notifications Read
        },
        {
          id = "ce47b3e926ba4fb2804528f59d5bf680" # Custom Dashboards Read
        },
        {
          id = "cf9353ed7978436e8fb20c03fce26449" # Cloudforce One Read
        },
        {
          id = "cfa2e2893226455c9b945914969dff7c" # Account Security Center Insights Write
        },
        {
          id = "cfa964bcdafc4ab39704e7476154e41b" # Account DNS Settings Read
        },
        {
          id = "cfcbe618502b47378b5f93927ece1add" # Cloud Workload Security Read
        },
        {
          id = "cfd39eebc07c4e3ea849e4b3d2644637" # Workers Containers Read
        },
        {
          id = "d07270cea5484b08ad6440c985af2148" # Address Maps Read
        },
        {
          id = "d2211ced11a34102bd128dd5b3910a7c" # Account Custom Asset Read
        },
        {
          id = "d229766a2f7f4d299f20eaa8c9b1fde9" # Workers R2 Data Catalog Write
        },
        {
          id = "d2a1802cc9a34e30852f8b33869b2f3c" # Load Balancing: Monitors and Pools Write
        },
        {
          id = "d30c9ad8b5224e7cb8d41bcb4757effc" # Access: SSH Auditing Write
        },
        {
          id = "d320e35958c845c89e69098a4ea38f64" # Access: Tags Write
        },
        {
          id = "d376dac8822b439a991b795c87789e6f" # Access: Users Write
        },
        {
          id = "d44ed14bcc4340b194d3824d60edad3f" # DDoS Protection Write
        },
        {
          id = "d53395fae6e94699ae103cb9c98fa4f4" # Cloud Workload Security Deployment
        },
        {
          id = "d5812c023a5048b4882175a28952362d" # SCIM Provisioning
        },
        {
          id = "d7887c7a417e4cf2a69f1d01c1a1dc3b" # Auto Rag Read
        },
        {
          id = "d79c5e2a405b4516a322432287d40c31" # Application Security Reports Read
        },
        {
          id = "d7ba8d4dce414197a3efab21b2f87eb8" # Workers Editor
        },
        {
          id = "da1261c3d38544a4bba805b22566f8b6" # Workers Metadata Read-Only
        },
        {
          id = "da5bb637b72a4a29886c23489398b770" # Email Routing Suppressions Read
        },
        {
          id = "da5fe84b9c5446a0a5955b673fafa288" # CASB Read
        },
        {
          id = "da6d2d6f2ec8442eaadda60d13f42bca" # DNS Firewall Write
        },
        {
          id = "db37e5f1cb1a4e1aabaef8deaea43575" # Account: SSL and Certificates Write
        },
        {
          id = "db3d398df73946acb755c05b69edfc30" # MCP Portals Write
        },
        {
          id = "dc44f27f48ab405392a5f69fe822bd01" # Account DNS Settings Write
        },
        {
          id = "de21485a24744b76a004aa153898f7fe" # Stream Read
        },
        {
          id = "de62b15d79cc4d8d9c7b443c656eadbd" # Realtime
        },
        {
          id = "de7a688cc47d43bd9ea700b467a09c96" # Account Firewall Access Rules Read
        },
        {
          id = "de99c87e48d642ce8c985d027905b475" # Access: SCIM Population Read
        },
        {
          id = "dee7c22a57674abea8f942110b094717" # DDoS Botnet Feed Read
        },
        {
          id = "df1577df30ee46268f9470952d7b0cdf" # Intel Read
        },
        {
          id = "dfe525ec7b07472c827d8d009178b2ac" # Radar Read
        },
        {
          id = "e086da7e2179491d91ee5f35b3ca210a" # Workers Scripts Write
        },
        {
          id = "e0e0edfbe8834df3b51424ba4fb7bb5f" # Cloudflare Zero Trust Secure DNS Locations Write
        },
        {
          id = "e247aedd66bd41cc9193af0213416666" # Pages Read
        },
        {
          id = "e2980d9241cf4939bbbd74fdc43b9651" # Cloudflare One Networks Write
        },
        {
          id = "e34111af393449539859485aa5ddd5bd" # Pipelines Write
        },
        {
          id = "e4589eb09e63436686cd64252a3aebeb" # Email Routing Addresses Write
        },
        {
          id = "e5e805d0a90441b58e8c7a41aa1cf85e" # AI Search Run
        },
        {
          id = "e763fae6ee95443b8f56f19213c5f2a5" # IP Prefixes: BGP On Demand Read
        },
        {
          id = "e7e40392e132414fb68890c3328bdc6a" # Access: Keys Write
        },
        {
          id = "e84fd345697c4036a14e7810da036e1a" # Agents Gateway Write
        },
        {
          id = "e985ca9351db460faebbe8681c48e560" # Access: SCIM Logs Read
        },
        {
          id = "e9e3e5ccdebf43dbb1c9576fe74dfaab" # Access: Policies Write
        },
        {
          id = "e9f973896a184b1ca9d6a85a44efe55b" # Resource Sharing Read
        },
        {
          id = "eb56a6953c034b9d97dd838155666f06" # Account API Tokens Read
        },
        {
          id = "ecbbebe25a014fa793d5226d6218303c" # Resource Library Write
        },
        {
          id = "ece81d7757ff406cad61f221a4920d55" # Account Security Center Insights Read
        },
        {
          id = "eeffa4d16812430cb4a0ae9e7f46fc24" # Constellation Read
        },
        {
          id = "efb81b5cd37d49f3be1da9363a6d7a19" # Zero Trust Report
        },
        {
          id = "efea2ab8357b47888938f101ae5e053f" # Cloudflare Tunnel Read
        },
        {
          id = "f0ba3733e746429182fcd40ec648c066" # Trust and Safety Read
        },
        {
          id = "f2f1e4d555854b8593912806eb459691" # Access: Groups Write
        },
        {
          id = "f3145562cdc84fb5ad1452e752083151" # Messaging Read
        },
        {
          id = "f3604047d46144d2a3e9cf4ac99d7f16" # Allow Request Tracer Read
        },
        {
          id = "f45430d92e2b4a6cb9f94f2594c141b8" # Workers R2 SQL Read
        },
        {
          id = "f5d857f67f144e3c8bacea88c17d4a13" # Zero Trust: PII Read
        },
        {
          id = "f6f99815bf8f4f7abffe6bc73873a5b9" # Access: Tags Read
        },
        {
          id = "f7f0eda5697f475c90846e879bab8666" # Workers KV Storage Write
        },
        {
          id = "f9e1ba803b8d4d52b4d4184825b07a28" # Artifacts Write
        },
        {
          id = "fa4f07d72d5546aabb6bec9a4a399045" # Flagship Read
        },
        {
          id = "fb39996ee9044d2a8725921e02744b39" # Account Rulesets Read
        },
        {
          id = "fd7f886c75a244389e892c4c3c068292" # Pubsub Configuration Read
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.*" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "0661ff47aa3a4786beab3b8128e0cd24" # Cloud Connector Read
        },
        {
          id = "06f0526e6e464647bd61b63c54935235" # Config Settings Write
        },
        {
          id = "07bea2220b2343fa9fae15656c0d8e88" # Bot Management Read
        },
        {
          id = "094547ab6e77498c8c4dfa87fadd5c51" # Apps Write
        },
        {
          id = "0a6cfe8cd3ed445e918579e2fb13087b" # Zone DNS Settings Read
        },
        {
          id = "0ac90a90249747bca6b047d97f0803e9" # Zone Transform Rules Write
        },
        {
          id = "0d24e472a9654642a97df736e8b0d980" # Fraud Detection Read
        },
        {
          id = "0fd9d56bc2da43ad8ea22d610dd8cab1" # Managed headers Write
        },
        {
          id = "1047880d37b649b49db4a504a245896f" # Email Security DMARC Reports Read
        },
        {
          id = "19637fbb73d242c0a92845d8db0b95b1" # AI Audit Read
        },
        {
          id = "1b1ea24cf0904d33903f0cc7e54e280f" # Zone Versioning Read
        },
        {
          id = "1b600d9d8062443e986a973f097e728a" # Email Routing Rules Read
        },
        {
          id = "1ba6ab4cacdb454b913bbb93e1b8cb8c" # AI Audit Write
        },
        {
          id = "2002629aaff0454085bf5a201ed70a72" # Bot Management Feedback Report Write
        },
        {
          id = "2072033d694d415a936eaeb94e6405b8" # Workers Routes Read
        },
        {
          id = "20e5ea084b2f491c86b8d8d90abff905" # Config Settings Read
        },
        {
          id = "211a4c0feb3e43b3a2d41f1443a433e7" # Zone Transform Rules Read
        },
        {
          id = "24fc124dc8254e0db468e60bf410c800" # Waiting Rooms Write
        },
        {
          id = "28f4b596e7d643029c524985477ae49a" # Workers Routes Write
        },
        {
          id = "2a69899475004f5dbe8a99c5244ab23d" # Zone Custom Asset Read
        },
        {
          id = "2eee71c9364c4cacaf469e8370f09056" # Email Security DMARC Reports Write
        },
        {
          id = "3030687196b94b638145a3953da2b699" # Zone Settings Write
        },
        {
          id = "319f5059d33a410da0fac4d35a716157" # Managed headers Read
        },
        {
          id = "3245da1cf36c45c3847bb9b483c62f97" # Cache Settings Read
        },
        {
          id = "3b94c49258ec4573b06d51d99b6416c0" # Bot Management Write
        },
        {
          id = "3e0b5820118e47f3922f7c989e673882" # Logs Write
        },
        {
          id = "43137f8d07884d3198dc0ee77ca6e79b" # Firewall Services Write
        },
        {
          id = "4755a26eedb94da69e1066d98aa820be" # DNS Write
        },
        {
          id = "4b79f5066b1d408b832ef4407f686c5b" # Precursor Write
        },
        {
          id = "4bd3fb513a23494aa1341a7e1eb6e080" # Response Compression Write
        },
        {
          id = "4ec32dfcb35641c5bb32d5ef1ab963b4" # Firewall Services Read
        },
        {
          id = "517b21aee92c4d89936c976ba6e4be55" # Zone Settings Read
        },
        {
          id = "51be404b56244056868226263a44a632" # Bot Management Feedback Report Read
        },
        {
          id = "5af6a2f284144e95a89840408439adef" # Firewall for AI Write
        },
        {
          id = "5bdbde7e76144204a244274eac3eb0eb" # Zaraz Read
        },
        {
          id = "5e875a9694a340c6bfba2e88a0a59a42" # Payments Gateway Write
        },
        {
          id = "5ea6da42edb34811a78d1b007557c0ca" # Web3 Hostnames Write
        },
        {
          id = "6134079371904d8ebd77931c8ca07e50" # Domain Page Shield
        },
        {
          id = "685f9605fd4e44ec937b6a0db658e629" # Fraud Detection Write
        },
        {
          id = "69a7c8a8d0794770be19af6fa020d8e9" # Payments Gateway Read
        },
        {
          id = "69ca0c60ffc24f5386ccb38885112c44" # Zone Observability Read
        },
        {
          id = "6a70cfea8fe441a2b0caf820f8ade62d" # Zone Observability Write
        },
        {
          id = "6ced5d0d69b1422396909a62c38ab41b" # Domain API Gateway Read
        },
        {
          id = "6d7f2f5f5b1d4a0e9081fdc98d432fd1" # Load Balancers Write
        },
        {
          id = "6db4e222e21248ac96a3f4c2a81e3b41" # Access: Apps and Policies Revoke
        },
        {
          id = "74c654eb4aac40e28d6c6caa4c5aeb3d" # Snippets Read
        },
        {
          id = "74e1036f577a48528b78d2413b40538d" # Dynamic URL Redirects Write
        },
        {
          id = "79b3ec0d10ce4148a8f8bdc0cc5f97f2" # Email Routing Rules Write
        },
        {
          id = "7b32a91ece3140d4b3c2c56f23fc8e35" # Origin Read
        },
        {
          id = "7b7216b327b04b8fbc8f524e1f9b7531" # SSL and Certificates Read
        },
        {
          id = "82e64a83756745bbbb1c9c2701bf816b" # DNS Read
        },
        {
          id = "853643ed57244ed1a05a7c024af9ab5a" # Sanitize Read
        },
        {
          id = "86cdbc42964b47fcbe848cd250ef2464" # Zone Security Center Insights Write
        },
        {
          id = "87065285ab38463481e72815eefd18c3" # Page Shield Write
        },
        {
          id = "89bb8c37d46042e98b84560eaaa6379f" # Sanitize Write
        },
        {
          id = "89d5bf002389496e9994b8c30608b5d0" # Zaraz Edit
        },
        {
          id = "8e31f574901c42e8ad89140b28d42112" # Web3 Hostnames Read
        },
        {
          id = "9110d9dd749e464fb9f3961a2064efc5" # Disable ESC Write
        },
        {
          id = "93ae59e7a40c4287a57ff6e501186a63" # Response Compression Read
        },
        {
          id = "945315185a8f40518bf3e9e6d0bee126" # Domain Page Shield Read
        },
        {
          id = "959972745952452f8be2452be8cbb9f2" # Access: Apps and Policies Write
        },
        {
          id = "9858d41ad0164b57b7b8cd1a1b37b1b0" # Zone Security Center Insights Read
        },
        {
          id = "9c88f9c5bce24ce7af9a958ba9c504db" # Analytics Read
        },
        {
          id = "9fb7a64f8fdc41fdabaa6ed81c466798" # Zone Security Insights Partner Assets Read
        },
        {
          id = "9ff81cbbe65c400b97d92c3c1033cab6" # Cache Settings Write
        },
        {
          id = "a2431ca73b7d41f99c53303027392586" # Custom Pages Read
        },
        {
          id = "a2b55cd504d44ef18b7ba6a7f2b8fbb1" # Custom Errors Read
        },
        {
          id = "a2c61201f92a4e06a901f156795388a9" # Firewall for AI Read
        },
        {
          id = "a4308c6855c84eb2873e01b6cc85cbb3" # Origin Write
        },
        {
          id = "a9dba34cf5814d4ab2007b4ada0045bd" # Custom Errors Write
        },
        {
          id = "b415b70a4fd1412886f164451f20405c" # Page Rules Read
        },
        {
          id = "b88a3aa889474524bccea5cf18f122bf" # HTTP DDoS Managed Ruleset Write
        },
        {
          id = "c03055bc037c4ea9afb9a9f104b7b721" # SSL and Certificates Write
        },
        {
          id = "c244ec076974430a88bda1cdd992d0d9" # Custom Pages Write
        },
        {
          id = "c49f8d15f9f44885a544d945ef5aa6ae" # HTTP DDoS Managed Ruleset Read
        },
        {
          id = "c4a30cd58c5d42619c86a3c36c441e2d" # Logs Read
        },
        {
          id = "c4df38be41c247b3b4b7702e76eadae0" # Zone DNS Settings Write
        },
        {
          id = "c8fed203ed3043cba015a93ad1616f1f" # Zone Read
        },
        {
          id = "c9915d86fbff46af9dd945c0a882294b" # Zone Versioning Write
        },
        {
          id = "cab5202d07ef47beae788e6bc95cb6fe" # Waiting Rooms Read
        },
        {
          id = "cdeb15b336e640a2965df8c65052f1e0" # Zaraz Admin
        },
        {
          id = "d8e12db741544d1586ec1d6f5d3c7786" # Dynamic URL Redirects Read
        },
        {
          id = "dadeaf3abdf14126a77a35e0c92fc36e" # Snippets Write
        },
        {
          id = "dbc512b354774852af2b5a5f4ba3d470" # Zone WAF Read
        },
        {
          id = "de5cf65aae2140d6ba2e272db44e4fc1" # Precursor Read
        },
        {
          id = "e0dc25a0fbdf4286b1ea100e3256b0e3" # Health Checks Write
        },
        {
          id = "e17beae8b8cb423a99b1730f21238bed" # Cache Purge
        },
        {
          id = "e199d584e69344eba202452019deafe3" # Disable ESC Read
        },
        {
          id = "e6d2666161e84845a636613608cee8d5" # Zone Write
        },
        {
          id = "e9a975f628014f1d85b723993116f7d5" # Load Balancers Read
        },
        {
          id = "eafd71286d0e4fdca404a7b4d203c5c9" # Cloud Connector Write
        },
        {
          id = "eb258a38ea634c86a0c89da6b27cb6b6" # Access: Apps and Policies Read
        },
        {
          id = "ed07f6c337da4195b4e72a1fb2c6bcae" # Page Rules Write
        },
        {
          id = "f0235726de25444a84f704b7c93afadf" # Domain API Gateway
        },
        {
          id = "f6a7a748dad644ba9792d3f1d0204cc2" # Zone Custom Asset Write
        },
        {
          id = "fac65912d42144aa86b7dd33281bf79e" # Health Checks Read
        },
        {
          id = "fb6778dc191143babbfaa57993f1d275" # Zone WAF Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "0cc3a61731504c89b99ec1be78b77aa0" # API Tokens Read
        },
        {
          id = "3518d0f75557482e952c6762d3e64903" # Memberships Read
        },
        {
          id = "55a5e17cc99e4a3fa1f3432d262f2e55" # User Details Write
        },
        {
          id = "686d18d5ac6c441c867cbf6771e58a0a" # API Tokens Write
        },
        {
          id = "8acbe5bb0d54464ab867149d7f7cf8ac" # User Details Read
        },
        {
          id = "9201bc6f42d440968aaab0c6f17ebb1d" # Memberships Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.user.1d48430ad58ce029ea36c6736046e389" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "winget_extras_grafana" {
  name = "winget-extras-grafana"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "b89a480218d04ceb98b4fe57ca29dc1f" # Account Analytics Read
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.*" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "uptimeflare" {
  name = "pl4nty/UptimeFlare"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "05880cd1bdc24d8bae0be2136972816b" # Workers Tail Read
        },
        {
          id = "8d28297797f24fb8a0c332fe0866ec89" # Pages Write
        },
        {
          id = "bf7481a1826f439697cb59a20b22293e" # Workers R2 Storage Write
        },
        {
          id = "c1fde68c7bcc44588cbb6ddbc16d6480" # Account Settings Read
        },
        {
          id = "e086da7e2179491d91ee5f35b3ca210a" # Workers Scripts Write
        },
        {
          id = "f7f0eda5697f475c90846e879bab8666" # Workers KV Storage Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${local.account_id}" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "28f4b596e7d643029c524985477ae49a" # Workers Routes Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "3518d0f75557482e952c6762d3e64903" # Memberships Read
        },
        {
          id = "8acbe5bb0d54464ab867149d7f7cf8ac" # User Details Read
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.user.1d48430ad58ce029ea36c6736046e389" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "uptimeflare_runtime_2" {
  name = "pl4nty/UptimeFlare runtime"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "82e64a83756745bbbb1c9c2701bf816b" # DNS Read
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.${cloudflare_zone.com_au.id}" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "cloudflare_operator" {
  name = "homelab-cloudflare-operator"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "c07321b023e944ff818fec44d8203567" # Cloudflare Tunnel Write
        },
        {
          id = "c1fde68c7bcc44588cbb6ddbc16d6480" # Account Settings Read
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.*" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "4755a26eedb94da69e1066d98aa820be" # DNS Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "gateway_test" {
  name = "gateway-test"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "c07321b023e944ff818fec44d8203567" # Cloudflare Tunnel Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.*" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "4755a26eedb94da69e1066d98aa820be" # DNS Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "gateway_e2e" {
  name = "cloudflare-kubernetes-gateway-e2eTest"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        {
          id = "c07321b023e944ff818fec44d8203567" # Cloudflare Tunnel Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.*" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        {
          id = "4755a26eedb94da69e1066d98aa820be" # DNS Write
        },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
  ]
  status = "active"
}

import {
  to = cloudflare_account_token.cloudflare_gateway
  id = "20e0944718a914755e926a8ac51178d7/2c287d764369d8e068932cfbf43541f3"
}

import {
  to = cloudflare_account_token.winget_extras
  id = "20e0944718a914755e926a8ac51178d7/9fda3c0258be6e1c47664f824457f338"
}

import {
  to = cloudflare_api_token.e2e_localtest
  id = "242d06d660ee47da06c6bb94e632a057"
}

import {
  to = cloudflare_api_token.uptimeflare_runtime
  id = "58172360f254d4b81a96020111886c91"
}

import {
  to = cloudflare_api_token.backup
  id = "5c01af35772411798fe34e40771c0676"
}

import {
  to = cloudflare_api_token.external_dns
  id = "6b6cfb7ad02e4fa0ce88ceee2e1efedc"
}

import {
  to = cloudflare_api_token.homelab
  id = "7a027ac661316b91bc0f54b6f02daf8b"
}

import {
  to = cloudflare_api_token.winget_extras_grafana
  id = "a8dfce8e82a4f54d2cad5b0fae1f4acc"
}

import {
  to = cloudflare_api_token.uptimeflare
  id = "be168e4a9887a7cb7b2141f53750f7b0"
}

import {
  to = cloudflare_api_token.uptimeflare_runtime_2
  id = "c76c4fafaec722df262638aa679c211c"
}

import {
  to = cloudflare_api_token.cloudflare_operator
  id = "d5449f1fa9a15fff9905bd1e841a4ebb"
}

import {
  to = cloudflare_api_token.gateway_test
  id = "f4af9e2bc1d93bb4037cbbd9bdd6097e"
}

import {
  to = cloudflare_api_token.gateway_e2e
  id = "f5d61fecccbf1db4a32a252e8ea77fec"
}
