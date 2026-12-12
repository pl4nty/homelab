terraform {
  required_version = ">= 1.13"

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = "4.57.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "3.6.3"
    }
  }
}

# the TERRAFORM_GRAFANA_TOKEN secret, as TF_VAR_grafana_auth
variable "grafana_auth" {
  type      = string
  sensitive = true
}

provider "grafana" {
  url  = "https://tplant.grafana.net"
  auth = var.grafana_auth
  # app platform resources live in the stacks-<id> namespace
  stack_id = 498421
}
