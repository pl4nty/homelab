variable "SCHEMATIC_ID" {}
variable "TALOS_VERSION" {}
variable "KUBERNETES_VERSION" {}

group "default" {
  targets = ["installer", "kube-proxy"]
}

# the RK1 installer, where topf looks for it: <factory>/metal-installer/<schematic ID>:<Talos version>
target "installer" {
  context   = "talos"
  platforms = ["linux/arm64"]
  # as Image Factory, which pushes plain images
  attest    = ["type=provenance,disabled=true"]
  args = {
    SCHEMATIC_ID  = SCHEMATIC_ID
    TALOS_VERSION = TALOS_VERSION
  }
  tags = ["ghcr.io/pl4nty/talos/metal-installer/${SCHEMATIC_ID}:${TALOS_VERSION}"]
}

# k0s builds kube-proxy for riscv64 too, but talosctl upgrade-k8s can't use its v<version>-k0s.<build> tags
target "kube-proxy" {
  context    = "talos"
  dockerfile = "kube-proxy.Dockerfile"
  platforms  = ["linux/amd64", "linux/arm64", "linux/riscv64"]
  tags       = ["ghcr.io/pl4nty/talos/kube-proxy:${KUBERNETES_VERSION}"]
}
