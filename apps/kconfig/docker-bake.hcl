variable "TREES" {
  default = [
    { name = "Linux 7.3", arches = ["arm64", "x86_64", "riscv"], src = "https://github.com/torvalds/linux.git#v7.3" },
    { name = "Linux 6.18", arches = ["arm64", "x86_64", "riscv"], src = "https://github.com/torvalds/linux.git#v6.18" },
    { name = "Linux 6.12", arches = ["arm64", "x86_64", "riscv"], src = "https://github.com/torvalds/linux.git#v6.12" },
    { name = "Linux 6.6", arches = ["arm64", "x86_64", "riscv"], src = "https://github.com/torvalds/linux.git#v6.6" },
    { name = "Linux 6.1", arches = ["arm64", "x86_64", "riscv"], src = "https://github.com/torvalds/linux.git#v6.1" },
    {
      name = "SpacemiT K3 7.3", arches = ["riscv"],
      # renovate: branch=k3/hmp-on-7.3
      src = "https://github.com/spacemit-com/linux.git#ebfe32d2ba312b7c3953903e42a7929b15f10d9c"
    },
    { name = "SpacemiT K1 6.6", arches = ["riscv"], src = "https://gitee.com/bianbu-linux/linux-6.6.git#22c0f0c52f8302cd1e6bbfdc625bd533c33dd8ab" },
    {
      name = "Rockchip 6.12", arches = ["arm64"],
      # renovate: branch=develop-6.12
      src = "https://github.com/rockchip-linux/kernel.git#470f9dccbdc42e7b8a824d0a5c5640a10e9457d2"
    },
    {
      name = "Rockchip 6.6", arches = ["arm64"],
      # renovate: branch=develop-6.6
      src = "https://github.com/rockchip-linux/kernel.git#1ba51b059f25533c5529b7f68186190b47d6a7b3"
    },
    {
      name = "Rockchip 6.1", arches = ["arm64"],
      # renovate: branch=develop-6.1
      src = "https://github.com/rockchip-linux/kernel.git#77168c8d5ab82399f65a80e9f807b50ba37cf483"
    },
  ]
}

target "default" {
  args = {
    TREES = jsonencode(TREES)
  }
}
