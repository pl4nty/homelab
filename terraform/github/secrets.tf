data "github_actions_secrets" "this" {
  for_each = setunion(keys(local.repos), local.archived)
  name     = each.key
}

output "secrets" {
  value = {
    for name, repo in data.github_actions_secrets.this : name => repo.secrets[*].name if length(repo.secrets) > 0
  }
}
