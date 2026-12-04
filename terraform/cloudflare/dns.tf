resource "cloudflare_zone" "au" {
  account = {
    id = local.account_id
  }
  name   = "tplant.au"
  paused = false
  type   = "full"
}

resource "cloudflare_zone" "com_au" {
  account = {
    id = local.account_id
  }
  name   = "tplant.com.au"
  paused = false
  type   = "full"
}

resource "cloudflare_dns_record" "au_status_worker_a" {
  content                 = "8.24.243.2"
  include_shadow_metadata = false
  name                    = "status-worker.tplant.au"
  proxied                 = true
  ttl                     = 1
  type                    = "A"
  zone_id                 = cloudflare_zone.au.id
}

resource "cloudflare_dns_record" "au_apex_a" {
  content                 = "192.0.2.1"
  include_shadow_metadata = false
  name                    = "tplant.au"
  proxied                 = true
  ttl                     = 1
  type                    = "A"
  zone_id                 = cloudflare_zone.au.id
}

resource "cloudflare_dns_record" "au_apex_aaaa" {
  content                 = "100::"
  include_shadow_metadata = false
  name                    = "tplant.au"
  proxied                 = true
  ttl                     = 1
  type                    = "AAAA"
  zone_id                 = cloudflare_zone.au.id
}

resource "cloudflare_dns_record" "au_dmarc_txt" {
  content                 = "v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s;"
  include_shadow_metadata = false
  name                    = "_dmarc.tplant.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.au.id
}

resource "cloudflare_dns_record" "au_wildcard_domainkey_txt" {
  content                 = "v=DKIM1; p="
  include_shadow_metadata = false
  name                    = "*._domainkey.tplant.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.au.id
}

resource "cloudflare_dns_record" "au_apex_txt_spf" {
  content                 = "v=spf1 -all"
  include_shadow_metadata = false
  name                    = "tplant.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.au.id
}

resource "cloudflare_dns_record" "com_au_buildkitd_riscv_a" {
  content                 = "62.210.163.74"
  include_shadow_metadata = false
  name                    = "buildkitd-riscv.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "A"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_buildkit_riscv64_a" {
  content                 = "62.210.163.145"
  include_shadow_metadata = false
  name                    = "buildkit-riscv64.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "A"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_wildcard_chals_a" {
  content                 = "20.167.19.69"
  include_shadow_metadata = false
  name                    = "*.chals.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "A"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_buildkitd_riscv_aaaa" {
  content                 = "2001:bc8:1201:a08:a001:3ff:fe4a:8816"
  include_shadow_metadata = false
  name                    = "buildkitd-riscv.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "AAAA"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_autodiscover_cname" {
  content                 = "autodiscover.outlook.com"
  include_shadow_metadata = false
  name                    = "autodiscover.tplant.com.au"
  proxied                 = false
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_azexplorer_cname" {
  content                 = "azexplorer.azurewebsites.net"
  include_shadow_metadata = false
  name                    = "azexplorer.tplant.com.au"
  proxied                 = true
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_domainconnect_cname" {
  content                 = "_domainconnect.gd.domaincontrol.com"
  include_shadow_metadata = false
  name                    = "_domainconnect.tplant.com.au"
  proxied                 = false
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_garden_cname" {
  content                 = "garden-d59.pages.dev"
  include_shadow_metadata = false
  name                    = "garden.tplant.com.au"
  proxied                 = true
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_pdk1_domainkey_cname" {
  content                 = "pdk1._domainkey.9467db.dkim1.us.mgsend.org"
  include_shadow_metadata = false
  name                    = "pdk1._domainkey.tplant.com.au"
  proxied                 = false
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_pdk2_domainkey_cname" {
  content                 = "pdk2._domainkey.9467db.dkim1.us.mgsend.org"
  include_shadow_metadata = false
  name                    = "pdk2._domainkey.tplant.com.au"
  proxied                 = false
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_status_cname" {
  content                 = "uptimeflare-4ls.pages.dev"
  include_shadow_metadata = false
  name                    = "status.tplant.com.au"
  proxied                 = true
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_wildcard_test_chals_cname" {
  content                 = "test.mangofield-171327b4.australiaeast.azurecontainerapps.io"
  include_shadow_metadata = false
  name                    = "*.test.chals.tplant.com.au"
  proxied                 = false
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_apex_cname" {
  content                 = "garden-d59.pages.dev"
  include_shadow_metadata = false
  name                    = "tplant.com.au"
  proxied                 = true
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
  ttl     = 1
  type    = "CNAME"
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_apex_mx" {
  content                 = "329706630.pamx1.hotmail.com"
  include_shadow_metadata = false
  name                    = "tplant.com.au"
  priority                = 0
  proxied                 = false
  ttl                     = 1
  type                    = "MX"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_acme_challenge_chals_txt" {
  content                 = "\"D6y0d2xWtzFnJ4s82AabBH5b4wiyUFUT2NvfW10wBMQ\""
  include_shadow_metadata = false
  name                    = "_acme-challenge.chals.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_asuid_azexplorer_txt" {
  content                 = "\"07DECD08AE94E60DC4B76581DD4F3EF04D9C62C259572A51D1D3EC25B10B3392\""
  include_shadow_metadata = false
  name                    = "asuid.azexplorer.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_asuid_chals_txt" {
  content                 = "\"07DECD08AE94E60DC4B76581DD4F3EF04D9C62C259572A51D1D3EC25B10B3392\""
  include_shadow_metadata = false
  name                    = "asuid.chals.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_asuid_test_chals_txt" {
  content                 = "\"07DECD08AE94E60DC4B76581DD4F3EF04D9C62C259572A51D1D3EC25B10B3392\""
  include_shadow_metadata = false
  name                    = "asuid.test.chals.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_atproto_txt" {
  content                 = "\"did=did:plc:i2gbqk437noausnoo2k2yy7a\""
  include_shadow_metadata = false
  name                    = "_atproto.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_default_bimi_txt" {
  content                 = "v=BIMI1;l=https://files.tplant.com.au/wright.svg"
  include_shadow_metadata = false
  name                    = "default._bimi.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_dmarc_txt" {
  content                 = "v=DMARC1; p=quarantine; sp=reject; aspf=s; adkim=r; rua=mailto:0885fe1a027d43dbbe0454842faf93df@dmarc-reports.cloudflare.net"
  include_shadow_metadata = false
  name                    = "_dmarc.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_mta_sts_txt" {
  content                 = "v=STSv1; id=20231010T115131"
  include_shadow_metadata = false
  name                    = "_mta-sts.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_outlook_txt" {
  content                 = "329706630"
  include_shadow_metadata = false
  name                    = "_outlook.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_smtp_tls_txt" {
  content                 = "v=TLSRPTv1;rua=https://tls-rpt.tplant.com.au/v1/tls-rpt"
  include_shadow_metadata = false
  name                    = "_smtp._tls.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_apex_txt_ms1" {
  comment                 = "verification"
  content                 = "\"MS=ms13473913\""
  include_shadow_metadata = false
  name                    = "tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_apex_txt_spf" {
  content                 = "\"v=spf1 include:outlook.com include:mailgun.org -all\""
  include_shadow_metadata = false
  name                    = "tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_apex_txt_google" {
  content                 = "\"google-site-verification=dfKhh3CxydGLg8-rCO3eqI6gMeImjhtfntT-YMF9IFI\""
  include_shadow_metadata = false
  name                    = "tplant.com.au"
  proxied                 = false
  ttl                     = 3600
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_apex_txt_ms2" {
  content                 = "MS=ms66665608"
  include_shadow_metadata = false
  name                    = "tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_apex_txt_keybase" {
  content                 = "keybase-site-verification=zkvUnCx2intEZkCQY6N-6d-V8Oza4yNiD55spNMWt9g"
  include_shadow_metadata = false
  name                    = "tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

resource "cloudflare_dns_record" "com_au_visual_studio_marketplace_pl4nty_txt" {
  comment                 = "VS Code Marketplace publisher pl4nty domain verification"
  content                 = "\"7865bcb6-2de9-4d4e-8685-071c4a5febb9\""
  include_shadow_metadata = false
  name                    = "_visual-studio-marketplace-pl4nty.tplant.com.au"
  proxied                 = false
  ttl                     = 1
  type                    = "TXT"
  zone_id                 = cloudflare_zone.com_au.id
}

import {
  to = cloudflare_zone.au
  id = "9fbe47b2374bfea133ae563add2b0b10"
}

import {
  to = cloudflare_zone.com_au
  id = "c6d58f0468b50189fc78eeb9a62200c4"
}

import {
  to = cloudflare_dns_record.au_status_worker_a
  id = "9fbe47b2374bfea133ae563add2b0b10/d1e2d9c35e0a3dd4e7ba4d26c4ea1742"
}

import {
  to = cloudflare_dns_record.au_apex_a
  id = "9fbe47b2374bfea133ae563add2b0b10/c89d2480f0210ff6767934f576fc0290"
}

import {
  to = cloudflare_dns_record.au_apex_aaaa
  id = "9fbe47b2374bfea133ae563add2b0b10/b07e7f75f8067f16a9286ef2d471c4ae"
}

import {
  to = cloudflare_dns_record.au_dmarc_txt
  id = "9fbe47b2374bfea133ae563add2b0b10/755cb732fdec48fbd915102e20e8b743"
}

import {
  to = cloudflare_dns_record.au_wildcard_domainkey_txt
  id = "9fbe47b2374bfea133ae563add2b0b10/d751eca3a8170d18cf4f9af659efba31"
}

import {
  to = cloudflare_dns_record.au_apex_txt_spf
  id = "9fbe47b2374bfea133ae563add2b0b10/0b6a5dad5a6688fb42d4625601af87cb"
}

import {
  to = cloudflare_dns_record.com_au_buildkitd_riscv_a
  id = "c6d58f0468b50189fc78eeb9a62200c4/dd29233240d9aee541e64888d7b6a11a"
}

import {
  to = cloudflare_dns_record.com_au_buildkit_riscv64_a
  id = "c6d58f0468b50189fc78eeb9a62200c4/3ef934d968b21b0195ab3db78894392d"
}

import {
  to = cloudflare_dns_record.com_au_wildcard_chals_a
  id = "c6d58f0468b50189fc78eeb9a62200c4/d61d5e617b196c45e43ced75840e60e7"
}

import {
  to = cloudflare_dns_record.com_au_buildkitd_riscv_aaaa
  id = "c6d58f0468b50189fc78eeb9a62200c4/5f236cf84434ef210d935c1f711fa7da"
}

import {
  to = cloudflare_dns_record.com_au_autodiscover_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/e4c5645fab362289ffd8faf95e9204b0"
}

import {
  to = cloudflare_dns_record.com_au_azexplorer_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/bf9be5ddc2b02c7760d854cb66009639"
}

import {
  to = cloudflare_dns_record.com_au_domainconnect_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/31e0369441c85be1a5923599a93cd7b9"
}

import {
  to = cloudflare_dns_record.com_au_garden_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/72fac5bfb7ef11cdb64ef34bec7fe8ee"
}

import {
  to = cloudflare_dns_record.com_au_pdk1_domainkey_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/695e1d4a42918810e9e20464c2063eca"
}

import {
  to = cloudflare_dns_record.com_au_pdk2_domainkey_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/19bede1f6e02ebc8874c77eb55bacd46"
}

import {
  to = cloudflare_dns_record.com_au_status_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/0b879942e4a251540f24a0569061a51d"
}

import {
  to = cloudflare_dns_record.com_au_wildcard_test_chals_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/9f0bbd2c59fbad889d3969451eacab46"
}

import {
  to = cloudflare_dns_record.com_au_apex_cname
  id = "c6d58f0468b50189fc78eeb9a62200c4/abf60e17c71bf2e03b11460df9e00152"
}

import {
  to = cloudflare_dns_record.com_au_apex_mx
  id = "c6d58f0468b50189fc78eeb9a62200c4/7881eb48c65e137d8627a0fcf13f039e"
}

import {
  to = cloudflare_dns_record.com_au_acme_challenge_chals_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/680d7ea5079605140c13b9b9968734c1"
}

import {
  to = cloudflare_dns_record.com_au_asuid_azexplorer_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/a8f7e51d7fd476d1e493424e60a6c74d"
}

import {
  to = cloudflare_dns_record.com_au_asuid_chals_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/6287b3a96a23e7c06d860f79d307a23d"
}

import {
  to = cloudflare_dns_record.com_au_asuid_test_chals_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/9050270d7f5c1f1142496e81f3e85f61"
}

import {
  to = cloudflare_dns_record.com_au_atproto_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/a8aeebebfae128e3472e86428501525e"
}

import {
  to = cloudflare_dns_record.com_au_default_bimi_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/1764dfc80be27e034e3f2de1c5990e18"
}

import {
  to = cloudflare_dns_record.com_au_dmarc_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/7f0aff09e43663536b21d2a43123337e"
}

import {
  to = cloudflare_dns_record.com_au_mta_sts_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/df4108785218dd6d50830f14bd58a818"
}

import {
  to = cloudflare_dns_record.com_au_outlook_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/86345d826ee9398fc7ed4b2a0648edee"
}

import {
  to = cloudflare_dns_record.com_au_smtp_tls_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/97eae19f4ca873f7c6d2af393f33ad34"
}

import {
  to = cloudflare_dns_record.com_au_apex_txt_ms1
  id = "c6d58f0468b50189fc78eeb9a62200c4/2c9a43d7c9816566565d062d727c8c3f"
}

import {
  to = cloudflare_dns_record.com_au_apex_txt_spf
  id = "c6d58f0468b50189fc78eeb9a62200c4/b41626f4fd5e52bdaf58b9bc24ec21bf"
}

import {
  to = cloudflare_dns_record.com_au_apex_txt_google
  id = "c6d58f0468b50189fc78eeb9a62200c4/f957baf0da428579971c1ae327962f85"
}

import {
  to = cloudflare_dns_record.com_au_apex_txt_ms2
  id = "c6d58f0468b50189fc78eeb9a62200c4/ef03c586bdc33137968495aaa2de51fc"
}

import {
  to = cloudflare_dns_record.com_au_apex_txt_keybase
  id = "c6d58f0468b50189fc78eeb9a62200c4/d73a1eb1b4a6ba026de7bb137d27a088"
}

import {
  to = cloudflare_dns_record.com_au_visual_studio_marketplace_pl4nty_txt
  id = "c6d58f0468b50189fc78eeb9a62200c4/24c08f20af7431ce63f8447593bdccc7"
}
