# Mimir rules already email me through the Cloud Alertmanager's default receiver, so Grafana-managed
# rules reuse its address instead of putting it in a public repo
data "http" "cloud_alertmanager" {
  url = "https://tplant.grafana.net/api/alertmanager/grafanacloud-ngalertmanager/config/api/v1/alerts"
  request_headers = {
    Authorization = "Bearer ${var.grafana_auth}"
  }
}

locals {
  alert_email = one(one(jsondecode(data.http.cloud_alertmanager.response_body).alertmanager_config.receivers).email_configs).to
}

# the root notification policy's receiver, which integration rules route to
import {
  to = grafana_apps_notifications_receiver_v1beta1.default
  id = "65zh0p44jhgxm3w4ws75t37bw"
}

resource "grafana_apps_notifications_receiver_v1beta1" "default" {
  metadata {
    uid = "65zh0p44jhgxm3w4ws75t37bw"
  }

  spec {
    title = "grafana-default-email"

    email_v1 {
      uid       = "default-email"
      addresses = sensitive(split(",", local.alert_email))
    }
  }
}
