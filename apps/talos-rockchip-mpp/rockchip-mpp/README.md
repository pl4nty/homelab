# rockchip-mpp extension

## Installation

See [Installing Extensions](https://github.com/siderolabs/extensions#installing-extensions).
The modules aren't signed with the Talos key, so the installer also needs
`--extra-kernel-arg -module.sig_enforce`. With `rockchip-rknn` installed, also pass
`--extra-kernel-arg module_blacklist=rocket`, or rocket binds the NPU before rknpu.

## Usage

The patched stmmac Ethernet drivers replace the kernel's own, and autoload like them. The other
modules don't autoload: load `rk_vcodec` (`/dev/mpp_service`), `rga3` (`/dev/rga`) and
`rknpu` (the NPU's DRM render node).
`rk_vcodec` and `rga3` need the device tree nodes in `/usr/local/share/rockchip-mpp/rk3588-mpp.dtsi`
in the board DTB, which `talos/Dockerfile` adds when it builds the RK1 installer.

```yaml
apiVersion: v1alpha1
kind: KernelModuleConfig
name: rk_vcodec
---
apiVersion: v1alpha1
kind: KernelModuleConfig
name: rga3
---
apiVersion: v1alpha1
kind: KernelModuleConfig
name: rknpu
```

## Verifying

```bash
❯ talosctl -n <node> read /proc/modules
rga3 ... - Live ... (OE)
rk_vcodec ... - Live ... (OE)
rknpu ... - Live ... (OE)
vsi_iommu ... - Live ... (OE)
❯ talosctl -n <node> ls /dev | grep -E 'mpp_service|rga'
❯ talosctl -n <node> read /sys/module/stmmac/taint
OE
```
