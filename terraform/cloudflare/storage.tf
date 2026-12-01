resource "cloudflare_pages_project" "garden" {
  account_id = local.account_id
  build_config = {
    build_caching     = true
    build_command     = "npx quartz plugin install && npx quartz build"
    destination_dir   = "public"
    web_analytics_tag = "33a4b0c90fff4d318ca0ecdc293c4d42"
  }
  deployment_configs = {
    preview = {
      always_use_latest_compatibility_date = false
      build_image_major_version            = 2
      compatibility_date                   = "2024-04-09"
      fail_open                            = true
    }
    production = {
      always_use_latest_compatibility_date = false
      build_image_major_version            = 2
      compatibility_date                   = "2024-04-09"
      fail_open                            = true
    }
  }
  name              = "garden"
  production_branch = "main"
  source = {
    config = {
      owner                          = "pl4nty"
      owner_id                       = "21111317"
      path_includes                  = ["*"]
      pr_comments_enabled            = true
      preview_branch_excludes        = ["heap-*"]
      preview_branch_includes        = ["*"]
      preview_deployment_setting     = "custom"
      production_branch              = "main"
      production_deployments_enabled = true
      repo_id                        = "784175633"
      repo_name                      = "garden"
    }
    type = "github"
  }
}

resource "cloudflare_pages_project" "tplant" {
  account_id = local.account_id
  build_config = {
    build_caching     = true
    build_command     = "hugo --baseURL $CF_PAGES_URL"
    destination_dir   = "public"
    web_analytics_tag = "21e6cbe6159740ec9ef9edfc3dc0620a"
  }
  deployment_configs = {
    preview = {
      always_use_latest_compatibility_date = false
      build_image_major_version            = 2
      compatibility_date                   = "2023-01-29"
      env_vars = {
        HUGO_VERSION = {
          type  = "plain_text"
          value = "0.128.0"
        }
      }
      fail_open = true
    }
    production = {
      always_use_latest_compatibility_date = false
      build_image_major_version            = 2
      compatibility_date                   = "2023-01-29"
      env_vars = {
        HUGO_VERSION = {
          type  = "plain_text"
          value = "0.128.0"
        }
      }
      fail_open = true
    }
  }
  name              = "tplant"
  production_branch = "main"
  source = {
    config = {
      owner                          = "pl4nty"
      owner_id                       = "21111317"
      path_includes                  = ["*"]
      pr_comments_enabled            = true
      preview_branch_includes        = ["*"]
      preview_deployment_setting     = "all"
      production_branch              = "main"
      production_deployments_enabled = true
      repo_id                        = "156637095"
      repo_name                      = "blog"
    }
    type = "github"
  }
}

resource "cloudflare_pages_domain" "garden" {
  account_id   = local.account_id
  name         = "tplant.com.au"
  project_name = "garden"
}

resource "cloudflare_r2_bucket" "public" {
  account_id    = local.account_id
  jurisdiction  = "default"
  location      = "APAC"
  name          = "public"
  storage_class = "Standard"
}

resource "cloudflare_r2_bucket" "winget_extras" {
  account_id    = local.account_id
  jurisdiction  = "default"
  location      = "OC"
  name          = "winget-extras"
  storage_class = "Standard"
}

import {
  to = cloudflare_pages_project.garden
  id = "20e0944718a914755e926a8ac51178d7/garden"
}

import {
  to = cloudflare_pages_project.tplant
  id = "20e0944718a914755e926a8ac51178d7/tplant"
}

import {
  to = cloudflare_pages_domain.garden
  id = "20e0944718a914755e926a8ac51178d7/garden/tplant.com.au"
}

import {
  to = cloudflare_r2_bucket.public
  id = "20e0944718a914755e926a8ac51178d7/public/default"
}

import {
  to = cloudflare_r2_bucket.winget_extras
  id = "20e0944718a914755e926a8ac51178d7/winget-extras/default"
}
