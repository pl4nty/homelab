# kconfig

Search Linux Kconfig symbols and build a `.config` in the browser, for any kernel version and architecture, and for vendor trees such as [rockchip-linux/kernel](https://github.com/rockchip-linux/kernel) and SpacemiT's K1 ([Bianbu](https://gitee.com/bianbu-linux/linux-6.6)) and K3 ([spacemit-com/linux](https://github.com/spacemit-com/linux)) kernels.

- Pick a current mainline, stable or longterm release, or type any other version, branch or tag. Pick any architecture that the tree has.
- Paste the https URL of any other kernel git repository to open it.
- Start from any `*defconfig` in the tree, apply `*.config` fragments, or load your own `.config` (or `config.gz`) from a file or an https URL. `/<repo>/<ref>/<arch>?config=<url>` links load a config on open; GitHub and GitLab file pages are rewritten to their raw URLs.
- Each symbol shows its value, help, source location, and why it has that value: dependencies, `select`/`imply` sources, defaults and ranges, each evaluated against the current config.
- "Available in" shows which of the cached trees and architectures define the symbol.
- "Hardening" runs [kernel-hardening-checker](https://github.com/a13xp0p0v/kernel-hardening-checker)'s Kconfig checks against the current config, and each symbol lists the checks that use it.
- Download a full `.config` or a minimal `defconfig` (`make savedefconfig` format). Changes are kept per browser until the server restarts.

## Trees

`SOURCES` in `app.py` names the usual repositories; any other https git URL opens at its default branch. Linux versions come from [kernel.org's release list](https://www.kernel.org/releases.json), read again every hour, so new releases appear without a deploy. They are fetched from the [gregkh/linux](https://github.com/gregkh/linux) mirror of the stable tree, because git.kernel.org does not serve partial clones. Vendor repositories list their usual branches.

Trees are fetched and parsed on demand, and cached in `/data`:

1. The first visit to a tree fetches only `Kconfig*`, `scripts/`, `arch/*/configs/` and the top `Makefile`. A sparse, blobless fetch takes about 3 seconds.
2. The first visit to an architecture runs `index.py`. It parses the tree with [Kconfiglib](https://github.com/ulfalizer/Kconfiglib) and pickles the result, in about 4 seconds. `kconfiglib.patch` adds syntax newer than Kconfiglib 14.1.0: `transitional` (6.18), bare `modules`, and `depends on X if Y`.
3. Vendor branches are fetched again after a day. When less than a fifth of the volume is free, the least recently used trees are deleted.

Limits:

- Parsing runs the shell commands in a tree's Kconfig files, and any repository can be opened, so the pod runs untrusted code. It mounts no service account token and no secrets, but it can reach the cluster network.
- The toolchain is Clang and LLD for every architecture, as `make LLVM=1`, so `CC_IS_CLANG` is set and options that need GCC are not available. Clang has no backend for alpha, arc, csky, microblaze, nios2, openrisc, parisc, sh and xtensa. Symbols that test the compiler use an x86_64 target there.
- A kernel that needs a newer Clang than Debian's does not parse.
- One fetch or parse runs at a time.

## App

`app.py` is a [NiceGUI](https://nicegui.io) server. It unpickles a tree on first use and keeps the last few in memory; requests share one Kconfiglib instance per tree and load the visitor's config into it before each render.

## Develop

```sh
uv sync && patch .venv/lib/python3.14/site-packages/kconfiglib.py kconfiglib.patch
mkdir -p /tmp/data && KCONFIG_DATA=/tmp/data .venv/bin/python app.py
```
