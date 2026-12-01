resource "cloudflare_zero_trust_organization" "tplant" {
  account_id                                  = local.account_id
  allow_authenticate_via_warp                 = false
  auth_domain                                 = "tplant.cloudflareaccess.com"
  auto_redirect_to_identity                   = false
  deny_unmatched_requests                     = false
  deny_unmatched_requests_exempted_zone_names = []
  disable_end_user_app_creation               = false
  is_ui_read_only                             = false
  login_design = {
    background_color = "#000000"
  }
  mfa_required_for_all_apps = false
  name                      = "Tom's Lab"
  strict_service_token_auth = false
  warp_auth_non_browser_401 = false

  lifecycle {
    ignore_changes = [service_token_inactivity]
  }
}

resource "cloudflare_zero_trust_access_identity_provider" "entra" {
  account_id = local.account_id
  config = {
    client_id                  = "240a831e-f3cd-4154-bfbe-529b8a374e04"
    conditional_access_enabled = false
    directory_id               = "e1166daa-6cda-4ed4-9879-ffdf77c51cf5"
    login_page_auto_prompt     = false
    pkce_enabled               = true
    support_groups             = false
  }
  name = "Azure AD"
  scim_config = {
    enabled                  = false
    identity_update_behavior = "no_action"
    seat_deprovision         = false
    user_deprovision         = false
  }
  type = "azureAD"
}

resource "cloudflare_zero_trust_access_identity_provider" "otp" {
  account_id = local.account_id
  config = {
    login_page_auto_prompt = false
  }
  name = "tplant - Cloudflare Pages"
  type = "onetimepin"
}

resource "cloudflare_zero_trust_access_service_token" "home_assistant" {
  account_id = local.account_id
  duration   = "8760h"
  enabled    = false
  name       = "home-assistant"
}

resource "cloudflare_zero_trust_access_service_token" "hister_candy" {
  account_id = local.account_id
  duration   = "8760h"
  enabled    = true
  name       = "hister-candy"
}

resource "cloudflare_zero_trust_access_application" "kutt_create_admin" {
  account_id                = local.account_id
  allowed_idps              = [cloudflare_zero_trust_access_identity_provider.entra.id]
  app_launcher_visible      = true
  auto_redirect_to_identity = true
  destinations = [
    {
      type = "public"
      uri  = "l.tplant.au/create-admin"
    },
    {
      type = "public"
      uri  = "l.tplant.au/api/auth/create-admin"
    },
  ]
  domain                     = "l.tplant.au/create-admin"
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  name                       = "kutt-create-admin"
  options_preflight_bypass   = false
  policies = [
    {
      id         = "7abacb34-322f-4fa5-8754-f777ce73c693"
      precedence = 1
    },
  ]
  session_duration = "24h"
  type             = "self_hosted"
}

resource "cloudflare_zero_trust_access_application" "kutt" {
  account_id                = local.account_id
  app_launcher_visible      = false
  auto_redirect_to_identity = false
  destinations = [
    {
      type = "public"
      uri  = "l.tplant.au"
    },
  ]
  domain                     = "l.tplant.au"
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  name                       = "kutt"
  options_preflight_bypass   = false
  policies = [
    {
      id         = "b47ddbbe-ec37-4551-8b57-8c92f835eecc"
      precedence = 1
    },
  ]
  session_duration = "24h"
  type             = "self_hosted"
}

resource "cloudflare_zero_trust_access_application" "dawarich_api" {
  account_id                = local.account_id
  app_launcher_visible      = false
  auto_redirect_to_identity = false
  destinations = [
    {
      type = "public"
      uri  = "dawarich.tplant.au/api/"
    },
  ]
  domain                     = "dawarich.tplant.au/api/"
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  name                       = "dawarich-api"
  options_preflight_bypass   = false
  policies = [
    {
      id         = "40d41ab3-6a9b-4201-831b-bf24557780a0"
      precedence = 1
    },
  ]
  session_duration = "24h"
  type             = "self_hosted"
}

resource "cloudflare_zero_trust_access_application" "status_worker" {
  account_id                = local.account_id
  app_launcher_visible      = false
  auto_redirect_to_identity = false
  destinations = [
    {
      type = "public"
      uri  = "status-worker.tplant.au"
    },
  ]
  domain                     = "status-worker.tplant.au"
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  name                       = "status-worker"
  options_preflight_bypass   = false
  policies = [
    {
      id         = "cc035c45-cf56-4730-89bf-cbaca60179d2"
      precedence = 1
    },
  ]
  session_duration = "24h"
  type             = "self_hosted"
}

resource "cloudflare_zero_trust_access_application" "private" {
  account_id                = local.account_id
  allowed_idps              = [cloudflare_zero_trust_access_identity_provider.entra.id]
  app_launcher_visible      = false
  auto_redirect_to_identity = true
  destinations = [
    {
      type = "public"
      uri  = "*.tplant.au"
    },
  ]
  domain                     = "*.tplant.au"
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  name                       = "private"
  options_preflight_bypass   = false
  policies = [
    {
      id         = "d203895e-2afe-456b-aee1-0e59f976e348"
      precedence = 1
    },
    {
      id         = "929205d2-5c7e-4411-a193-11133950f104"
      precedence = 2
    },
  ]
  session_duration  = "730h"
  skip_interstitial = true
  type              = "self_hosted"
}

resource "cloudflare_zero_trust_access_application" "warp" {
  account_id                = local.account_id
  auto_redirect_to_identity = false
  domain                    = "tplant.cloudflareaccess.com/warp"
  name                      = "Warp Login App"
  policies = [
    {
      id         = "da8ab2c0-3ad8-40b1-b1c9-bf3cd5a12bb2"
      precedence = 1
    },
    {
      id         = "354d9856-1ede-442b-97f2-623b3a8c69c3"
      precedence = 2
    },
  ]
  session_duration = "24h"
  type             = "warp"
}

resource "cloudflare_zero_trust_access_application" "home_assistant" {
  account_id                = local.account_id
  app_launcher_visible      = true
  auto_redirect_to_identity = false
  destinations = [
    {
      type = "public"
      uri  = "home-assistant.tplant.au"
    },
  ]
  domain                     = "home-assistant.tplant.au"
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  name                       = "home-assistant"
  options_preflight_bypass   = false
  policies = [
    {
      id         = "58d8f6ec-32b6-4a24-8dba-78213ffed0c2"
      precedence = 1
    },
  ]
  session_duration = "24h"
  type             = "self_hosted"
}

resource "cloudflare_zero_trust_access_application" "public" {
  account_id                = local.account_id
  app_launcher_visible      = false
  auto_redirect_to_identity = false
  destinations = [
    {
      type = "public"
      uri  = "*.tplant.com.au"
    },
  ]
  domain                     = "*.tplant.com.au"
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  name                       = "public"
  options_preflight_bypass   = false
  policies = [
    {
      id         = "bb07e349-af21-47e7-aff5-0fca84dd7510"
      precedence = 1
    },
  ]
  session_duration = "24h"
  type             = "self_hosted"
}

import {
  to = cloudflare_zero_trust_organization.tplant
  id = "20e0944718a914755e926a8ac51178d7"
}

import {
  to = cloudflare_zero_trust_access_identity_provider.entra
  id = "accounts/20e0944718a914755e926a8ac51178d7/e841c50c-9ba5-4a63-972c-6bc6139b397a"
}

import {
  to = cloudflare_zero_trust_access_identity_provider.otp
  id = "accounts/20e0944718a914755e926a8ac51178d7/d048981b-6e6d-46bb-8466-65cf2317b992"
}

import {
  to = cloudflare_zero_trust_access_service_token.home_assistant
  id = "accounts/20e0944718a914755e926a8ac51178d7/695b7596-9919-444d-a4b4-b34a8bfa767a"
}

import {
  to = cloudflare_zero_trust_access_service_token.hister_candy
  id = "accounts/20e0944718a914755e926a8ac51178d7/cf409b47-07d4-4154-b9c8-7b1eb20fbf3f"
}

import {
  to = cloudflare_zero_trust_access_application.kutt_create_admin
  id = "accounts/20e0944718a914755e926a8ac51178d7/8da98934-8b20-43ee-8974-6a944a6bd130"
}

import {
  to = cloudflare_zero_trust_access_application.kutt
  id = "accounts/20e0944718a914755e926a8ac51178d7/3edc9101-9d3d-4cf7-8df9-a5dc7782a923"
}

import {
  to = cloudflare_zero_trust_access_application.dawarich_api
  id = "accounts/20e0944718a914755e926a8ac51178d7/822574b0-c865-4a52-a058-7eaf36e8166b"
}

import {
  to = cloudflare_zero_trust_access_application.status_worker
  id = "accounts/20e0944718a914755e926a8ac51178d7/edddf1a7-b907-4676-a028-4432acd82810"
}

import {
  to = cloudflare_zero_trust_access_application.private
  id = "accounts/20e0944718a914755e926a8ac51178d7/95dfdbe7-2bbb-4f2f-b7ce-112b783d3a76"
}

import {
  to = cloudflare_zero_trust_access_application.warp
  id = "accounts/20e0944718a914755e926a8ac51178d7/0b099fb7-7680-4e82-b09c-d8162d9621b8"
}

import {
  to = cloudflare_zero_trust_access_application.home_assistant
  id = "accounts/20e0944718a914755e926a8ac51178d7/4281c209-61dc-48b5-be05-49c0602cdb9a"
}

import {
  to = cloudflare_zero_trust_access_application.public
  id = "accounts/20e0944718a914755e926a8ac51178d7/4f22f604-bc80-4c72-8ece-b72e4c9f9763"
}
