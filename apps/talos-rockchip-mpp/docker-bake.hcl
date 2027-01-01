variable "ABBREV_TAG" {
  default = "v1.15.0"
}

target "default" {
  dockerfile = "Pkgfile"
  target     = "rockchip-mpp"
  platforms  = ["linux/arm64"]
  # as siderolabs/extensions, which builds with --provenance=false
  attest = ["type=provenance,disabled=true"]
  # the modules only load on this Talos version, so it tags main's build with it like Sidero's extensions
  tags = concat(["ghcr.io/pl4nty/${APP}:${TAG}"], LATEST ? ["ghcr.io/pl4nty/${APP}:${ABBREV_TAG}"] : [])
  # siderolabs/extensions v1.15.0
  args = {
    ABBREV_TAG   = ABBREV_TAG
    PKGS         = "v1.15.0-11-g5d965ca"
    PKGS_PREFIX  = "ghcr.io/siderolabs"
    TOOLS        = "v1.15.0"
    TOOLS_PREFIX = "ghcr.io/siderolabs"
  }
}
