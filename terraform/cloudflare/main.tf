terraform {
  required_version = ">= 1.13"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
  }
}

# the token comes from the CLOUDFLARE_API_TOKEN env var
provider "cloudflare" {}

locals {
  account_id = "20e0944718a914755e926a8ac51178d7"
}
