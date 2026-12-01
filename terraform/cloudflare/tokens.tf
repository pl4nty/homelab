data "cloudflare_account_tokens" "all" {
  account_id = local.account_id
}

data "cloudflare_api_tokens" "all" {}

output "account_tokens" {
  value = { for t in data.cloudflare_account_tokens.all.result : t.id => t.name }
}

output "api_tokens" {
  value = { for t in data.cloudflare_api_tokens.all.result : t.id => t.name }
}
