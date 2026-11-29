import gzip
import json
import os
import pickle
import re
import shutil
import subprocess
import sys
import tempfile
import threading
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
from pathlib import Path

import kconfiglib

SPARSE = ["/Makefile", "**/Kconfig*", "/scripts/", "/arch/*/configs/"]
SRCARCH = {"x86_64": "x86"}
CROSS = {"arm64": "aarch64-linux-gnu-", "riscv": "riscv64-linux-gnu-"}

sys.setrecursionlimit(1_000_000)
threading.stack_size(1 << 30)


def fetch(src, dest):
    url, ref = src.split("#")
    git = ["git", "-C", dest]
    subprocess.run(["git", "init", "-q", dest], check=True)
    subprocess.run([*git, "sparse-checkout", "set", "--no-cone", *SPARSE], check=True)
    steps = [
        ["fetch", "-q", "--depth=1", "--filter=blob:none", url, ref],
        ["checkout", "-q", "FETCH_HEAD"],
    ]
    for _ in range(3):
        if all(subprocess.run([*git, *step], check=False).returncode == 0 for step in steps):
            break
    else:
        raise RuntimeError(f"couldn't fetch {src}")
    commit = subprocess.run(
        [*git, "rev-parse", "HEAD"], check=True, capture_output=True, text=True
    ).stdout.strip()
    version = re.findall(
        r"^(?:VERSION|PATCHLEVEL|SUBLEVEL) = (\d+)", (dest / "Makefile").read_text(), re.MULTILINE
    )
    return {"repo": url.removesuffix(".git"), "commit": commit, "version": ".".join(version)}


def index(src, dest, arch, version):
    srcarch = SRCARCH.get(arch, arch)
    cross = CROSS.get(arch, "")
    os.environ.update(
        srctree=str(src),
        ARCH=arch,
        SRCARCH=srcarch,
        KERNELVERSION=version,
        CC=f"{cross}gcc",
        LD=f"{cross}ld",
        HOSTCC="gcc",
        HOSTCXX="g++",
        RUSTC="rustc",
        BINDGEN="bindgen",
        PAHOLE="pahole",
    )
    kconf = kconfiglib.Kconfig("Kconfig", warn=False)
    kconf._readline = None
    with ThreadPoolExecutor(1) as deep_stack:
        data = deep_stack.submit(pickle.dumps, kconf).result()
    shutil.copytree(src / "arch" / srcarch / "configs", dest)
    dest.with_suffix(".pickle.gz").write_bytes(gzip.compress(data, mtime=0))
    return [s.name for s in kconf.unique_defined_syms]


def main():
    trees = json.loads(sys.argv[1])
    out = Path(sys.argv[2])
    names = {}
    with tempfile.TemporaryDirectory() as work, ProcessPoolExecutor() as pool:
        jobs = {}
        for tree in trees:
            tree["id"] = tree["name"].lower().replace(" ", "-")
            src = Path(work, tree["id"])
            tree |= fetch(tree.pop("src"), src)
            for arch in tree["arches"]:
                dest = out / tree["id"] / arch
                jobs[f"{tree['id']}/{arch}"] = pool.submit(index, src, dest, arch, tree["version"])
        for key, job in jobs.items():
            for name in job.result():
                names.setdefault(name, []).append(key)
    (out / "trees.json").write_text(json.dumps({"trees": trees, "names": names}))


if __name__ == "__main__":
    main()
