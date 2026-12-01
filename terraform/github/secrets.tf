data "github_actions_secrets" "this" {
  for_each = setunion(keys(local.repos), local.archived)
  name     = each.key
}

data "github_dependabot_secrets" "this" {
  for_each = setunion(keys(local.repos), local.archived)
  name     = each.key
}

output "secrets" {
  value = {
    for name in sort(setunion(keys(local.repos), local.archived)) : name => {
      actions    = data.github_actions_secrets.this[name].secrets[*].name
      dependabot = data.github_dependabot_secrets.this[name].secrets[*].name
    } if length(data.github_actions_secrets.this[name].secrets) + length(data.github_dependabot_secrets.this[name].secrets) > 0
  }
}
