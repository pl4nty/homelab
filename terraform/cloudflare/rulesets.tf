resource "cloudflare_ruleset" "account_redirect" {
  account_id = local.account_id
  kind       = "root"
  name       = "default"
  phase      = "http_request_redirect"
  rules = [
    {
      action = "redirect"
      action_parameters = {
        from_list = {
          key  = "http.request.full_uri"
          name = "default1"
        }
      }
      description = "default1"
      enabled     = true
      expression  = "http.request.full_uri in $default1"
      ref         = "8ced9f8c5eff432199dcbebe9c0bf14a"
    },
  ]
}

resource "cloudflare_ruleset" "au_dynamic_redirect" {
  kind    = "zone"
  name    = "default"
  phase   = "http_request_dynamic_redirect"
  zone_id = cloudflare_zone.au.id
}

resource "cloudflare_ruleset" "au_firewall_custom" {
  kind  = "zone"
  name  = "default"
  phase = "http_request_firewall_custom"
  rules = [
    {
      action = "skip"
      action_parameters = {
        products = ["bic"]
      }
      description = "kasm"
      enabled     = true
      expression  = "(http.host eq \"kasm.tplant.au\")"
      logging = {
        enabled = true
      }
      ref = "c6d6133b3e2a4026a7164e32638e184e"
    },
    {
      action      = "block"
      description = "Block AI Scrapers and Crawlers rule"
      enabled     = false
      expression  = "(cf.verified_bot_category eq \"AI Crawler\" and http.host ne \"home-assistant.tplant.au\")"
      ref         = "640a9e42e139426e91934e71eff08711"
    },
  ]
  zone_id = cloudflare_zone.au.id
}

resource "cloudflare_ruleset" "au_config_settings" {
  kind  = "zone"
  name  = "default"
  phase = "http_config_settings"
  rules = [
    {
      action = "set_config"
      action_parameters = {
        rocket_loader = false
      }
      description = "disable rocket loader"
      enabled     = true
      expression  = "(http.host eq \"rss.tplant.au\") or (http.host eq \"qb.tplant.au\") or (http.host eq \"longhorn.tplant.au\") or (http.host eq \"hister.tplant.au\") or (http.host eq \"search.tplant.au\")"
      ref         = "a4ec914becc646449b747e58aade6d8f"
    },
  ]
  zone_id = cloudflare_zone.au.id
}

resource "cloudflare_ruleset" "au_response_headers_transform" {
  kind  = "zone"
  name  = "default"
  phase = "http_response_headers_transform"
  rules = [
    {
      action = "rewrite"
      action_parameters = {
        headers = {
          x-clacks-overhead = {
            operation = "add"
            value     = "GNU Terry Pratchett"
          }
        }
      }
      description = "x-clacks-overhead"
      enabled     = true
      expression  = "true"
      ref         = "59fd466f47c84dd593bd9d898c71af4d"
    },
  ]
  zone_id = cloudflare_zone.au.id
}

resource "cloudflare_ruleset" "com_au_response_headers_transform" {
  kind  = "zone"
  name  = "default"
  phase = "http_response_headers_transform"
  rules = [
    {
      action = "rewrite"
      action_parameters = {
        headers = {
          x-clacks-overhead = {
            operation = "set"
            value     = "GNU Terry Pratchett"
          }
        }
      }
      description = "x-clacks-overhead"
      enabled     = true
      expression  = "true"
      ref         = "687f4028ef19444ca4355ad1ff5299be"
    },
    {
      action = "rewrite"
      action_parameters = {
        headers = {
          Content-Type = {
            operation = "set"
            value     = "text/html"
          }
        }
      }
      description = "ataxx"
      enabled     = true
      expression  = "(http.host eq \"ataxx.tplant.com.au\" and http.request.uri eq \"/\") or (http.host eq \"shapes.tplant.com.au\" and http.request.uri eq \"/\")"
      ref         = "3554880f61884ec9b07e1f8bd1cda1b0"
    },
    {
      action = "rewrite"
      action_parameters = {
        headers = {
          Content-Type = {
            operation = "set"
            value     = "application/javascript"
          }
        }
      }
      description = "Content-Type js"
      enabled     = true
      expression  = "(http.host eq \"ataxx.tplant.com.au\" and ends_with(http.request.uri, \".js\")) or (http.host eq \"shapes.tplant.com.au\" and ends_with(http.request.uri, \".js\")) or (http.host eq \"jwtms.tplant.com.au\" and http.request.uri contains \"/bundles/\")"
      ref         = "ad05ec26f9194924927b0820715e0e4b"
    },
    {
      action = "rewrite"
      action_parameters = {
        headers = {
          Content-Type = {
            operation = "set"
            value     = "application/jrd+json"
          }
        }
      }
      description = "webfinger"
      enabled     = true
      expression  = "(http.request.uri.path eq \"/.well-known/webfinger\")"
      ref         = "b512a03c90944ff082c4061488cfff53"
    },
    {
      action = "rewrite"
      action_parameters = {
        headers = {
          x-ms-meta-sourceversion = {
            operation = "set"
            value     = "2026.12.121.2408"
          }
        }
      }
      description = "winget-extras-sourceversion"
      enabled     = true
      expression  = "(http.host eq \"winget.tplant.com.au\" and starts_with(http.request.uri.path, \"/cache/\") and ends_with(http.request.uri.path, \".msix\"))"
      ref         = "f3cb082698cf49faa45eff3ad447c5e9"
    },
  ]
  zone_id = cloudflare_zone.com_au.id

  # pl4nty/winget-extras sets this on publish
  lifecycle {
    ignore_changes = [rules[4].action_parameters.headers["x-ms-meta-sourceversion"].value]
  }
}

resource "cloudflare_ruleset" "com_au_dynamic_redirect" {
  kind  = "zone"
  name  = "default"
  phase = "http_request_dynamic_redirect"
  rules = [
    {
      action = "redirect"
      action_parameters = {
        from_value = {
          preserve_query_string = true
          status_code           = 301
          target_url = {
            expression = "concat(\"https://tplant.com.au\",http.request.uri.path)"
          }
        }
      }
      description = "well-known paths"
      enabled     = true
      expression  = "(http.host ne \"tplant.com.au\" and http.request.uri.path eq \"/robots.txt\") or (http.host ne \"tplant.com.au\" and starts_with(http.request.uri.path, \"/.well-known/\") and http.host ne \"mta-sts.tplant.com.au\" and not starts_with(http.request.uri.path, \"/.well-known/oauth-\") and http.host ne \"mcp.tplant.com.au\")"
      ref         = "bc05592345784821ad52f748891da07c"
    },
    {
      action = "redirect"
      action_parameters = {
        from_value = {
          preserve_query_string = true
          status_code           = 301
          target_url = {
            expression = "wildcard_replace(http.request.full_uri, r\"https://garden.tplant.com.au/microsoft/*\", r\"https://garden.tplant.com.au/notes/microsoft/$${1}\")"
          }
        }
      }
      description = "garden /microsoft"
      enabled     = true
      expression  = "(http.request.full_uri wildcard r\"https://garden.tplant.com.au/microsoft/*\")"
      ref         = "4ac195723cc345e4980d50b470c5ffb6"
    },
  ]
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_ruleset" "com_au_config_settings" {
  kind  = "zone"
  name  = "default"
  phase = "http_config_settings"
  rules = [
    {
      action = "set_config"
      action_parameters = {
        autominify = {
          css  = false
          html = false
          js   = false
        }
        rocket_loader = false
      }
      description = "disable minify"
      enabled     = true
      expression  = "(http.host eq \"ctfnote.tplant.com.au\") or (http.host eq \"hedgedoc-v1.tplant.com.au\") or (http.host eq \"azexplorer.tplant.com.au\")"
      ref         = "7e864e4f0dc34f5588e43c5040312f45"
    },
    {
      action = "set_config"
      action_parameters = {
        disable_zaraz = true
      }
      description = "disable zaraz"
      enabled     = true
      expression  = "(http.host eq \"paste.tplant.com.au\") or (starts_with(http.host, \"paste-pr-\"))"
    },
  ]
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_ruleset" "com_au_firewall_custom" {
  kind  = "zone"
  name  = "default"
  phase = "http_request_firewall_custom"
  rules = [
    {
      action      = "block"
      description = "Block AI Scrapers and Crawlers rule"
      enabled     = false
      expression  = "(cf.verified_bot_category eq \"AI Crawler\" and http.host ne \"obot.tplant.com.au\")"
      ref         = "d4c1208e7bee4043afa199c83e0279cd"
    },
    {
      action      = "block"
      description = "read-only photoprism"
      enabled     = true
      expression  = "(http.host eq \"stickers-old.tplant.com.au\" and not http.request.method in {\"GET\" \"HEAD\" \"OPTIONS\"} and http.request.uri.path ne \"/api/v1/session\")"
      ref         = "75d582c8e4e54b989a2d5262fc92d44f"
    },
  ]
  zone_id = cloudflare_zone.com_au.id
}

resource "cloudflare_ruleset" "com_au_cache_settings" {
  kind  = "zone"
  name  = "default"
  phase = "http_request_cache_settings"
  rules = [
    {
      action = "set_cache_settings"
      action_parameters = {
        cache = true
      }
      description = "Cache everything [Template]"
      enabled     = true
      expression  = "true"
      ref         = "74ed01c5296f4295b41748031b487ea6"
    },
  ]
  zone_id = cloudflare_zone.com_au.id
}

import {
  to = cloudflare_ruleset.account_redirect
  id = "accounts/20e0944718a914755e926a8ac51178d7/760102b6f0ea4459901fb57e5bbbeeee"
}

import {
  to = cloudflare_ruleset.au_dynamic_redirect
  id = "zones/9fbe47b2374bfea133ae563add2b0b10/8390b26d5edd406dbc274a2960f0c88b"
}

import {
  to = cloudflare_ruleset.au_firewall_custom
  id = "zones/9fbe47b2374bfea133ae563add2b0b10/49f59b31caf04dd09854c4bdacde8c26"
}

import {
  to = cloudflare_ruleset.au_config_settings
  id = "zones/9fbe47b2374bfea133ae563add2b0b10/9eec6a9cdea145cfa235c48a76f246d3"
}

import {
  to = cloudflare_ruleset.au_response_headers_transform
  id = "zones/9fbe47b2374bfea133ae563add2b0b10/0798bb448f5f464ea4e58eed26459bcb"
}

import {
  to = cloudflare_ruleset.com_au_response_headers_transform
  id = "zones/c6d58f0468b50189fc78eeb9a62200c4/35d3c1fa47d24dc88fc78408e3de7425"
}

import {
  to = cloudflare_ruleset.com_au_dynamic_redirect
  id = "zones/c6d58f0468b50189fc78eeb9a62200c4/f896b65325234b5e9237037f246348a2"
}

import {
  to = cloudflare_ruleset.com_au_config_settings
  id = "zones/c6d58f0468b50189fc78eeb9a62200c4/1b193f95038d41fbb1fada082591cd56"
}

import {
  to = cloudflare_ruleset.com_au_firewall_custom
  id = "zones/c6d58f0468b50189fc78eeb9a62200c4/c406a7ffc4f24f54b9cab1486b72ff01"
}

import {
  to = cloudflare_ruleset.com_au_cache_settings
  id = "zones/c6d58f0468b50189fc78eeb9a62200c4/a12d4ade9c4548d48efa3a3097aca60f"
}
