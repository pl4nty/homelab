resource "grafana_cloud_integration" "etcd" {
  slug = "etcd"
}

resource "grafana_cloud_integration" "linux_node" {
  slug = "linux-node"
}
