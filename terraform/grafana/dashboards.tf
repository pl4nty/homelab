import {
  to = grafana_dashboard.cloudflare_tunnels
  id = "V1SL92dVo"
}

resource "grafana_dashboard" "cloudflare_tunnels" {
  config_json = file("${path.module}/dashboards/cloudflare_tunnels.json")
}

import {
  to = grafana_dashboard.flux_cluster
  id = "flux-cluster"
}

resource "grafana_dashboard" "flux_cluster" {
  config_json = file("${path.module}/dashboards/flux_cluster.json")
}

import {
  to = grafana_dashboard.flux_control_plane
  id = "flux-control-plane"
}

resource "grafana_dashboard" "flux_control_plane" {
  config_json = file("${path.module}/dashboards/flux_control_plane.json")
}

import {
  to = grafana_dashboard.flux_logs
  id = "flux-logs"
}

resource "grafana_dashboard" "flux_logs" {
  config_json = file("${path.module}/dashboards/flux_logs.json")
}

import {
  to = grafana_dashboard.loki_syslog
  id = "lux4rd0labs_loki_syslog_aio_01"
}

resource "grafana_dashboard" "loki_syslog" {
  config_json = file("${path.module}/dashboards/loki_syslog.json")
}

import {
  to = grafana_dashboard.talos
  id = "dedwt29rt69s0b"
}

resource "grafana_dashboard" "talos" {
  config_json = file("${path.module}/dashboards/talos.json")
}

import {
  to = grafana_dashboard.winget_extras
  id = "winget-ae-ch"
}

resource "grafana_dashboard" "winget_extras" {
  config_json = file("${path.module}/dashboards/winget_extras.json")
}
