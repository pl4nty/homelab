terraform {
  required_version = ">= 1.13"

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = "4.56.0"
    }
  }
}

# the TERRAFORM_GRAFANA_TOKEN secret, as GRAFANA_AUTH
provider "grafana" {
  url = "https://tplant.grafana.net"
}
