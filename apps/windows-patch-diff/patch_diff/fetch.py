import gzip
import json
import urllib.request
from pathlib import Path

import pefile

from .common import BINS, SYMSTORE, binary, pdb_key

WINBINDEX = "https://winbindex.m417z.com/data/by_filename_compressed"
MSDL = "https://msdl.microsoft.com/download/symbols"
AMD64 = 0x8664


def download(url: str, dst: Path) -> bool:
    if dst.exists() and dst.stat().st_size:
        return True
    dst.parent.mkdir(parents=True, exist_ok=True)
    part = dst.with_name(dst.name + ".part")
    try:
        with urllib.request.urlopen(url, timeout=120) as r:
            part.write_bytes(r.read())
    except OSError as e:
        print("ERR", url, e)
        return False
    part.rename(dst)
    return True


def builds(name: str, os_version: str):
    """(release date, KB, sha256, timestamp, virtual size, version) per amd64 build."""
    index = BINS / name / "winbindex.json.gz"
    if not download(f"{WINBINDEX}/{name.lower()}.json.gz", index):
        return []
    with gzip.open(index) as f:
        entries = json.load(f)
    res = []
    for sha256, entry in entries.items():
        info = entry.get("fileInfo") or {}
        if info.get("machineType") != AMD64 or not info.get("timestamp"):
            continue
        for kb, update in ((entry.get("windowsVersions") or {}).get(os_version) or {}).items():
            date = (update.get("updateInfo") or {}).get("releaseDate", "")
            res.append(
                (
                    date,
                    kb,
                    sha256,
                    info["timestamp"],
                    info["virtualSize"],
                    info.get("version", ""),
                )
            )
    return sorted(res)


def fetch(name: str, release: str, os_version: str) -> int:
    """Download the build released on `release` (new) and the one before it (old), with PDBs."""
    found = builds(name, os_version)
    new = [b for b in found if b[0] == release]
    if not new:
        print(name, "not updated on", release)
        return 2
    new = new[-1]
    if any(b[0] < release and b[2] == new[2] for b in found):
        print(name, "unchanged")
        return 3
    old = [b for b in found if b[0] < release]
    if not old:
        print(name, "no earlier build")
        return 2
    for which, (date, kb, _, timestamp, size, version) in (("old", old[-1]), ("new", new)):
        dst = binary(name, which)
        if not download(f"{MSDL}/{name}/{timestamp:08X}{size:x}/{name}", dst):
            continue
        if key := pdb_key(pefile.PE(dst, fast_load=True)):
            pdb, signature = key
            download(f"{MSDL}/{pdb}/{signature}/{pdb}", SYMSTORE / pdb / signature / pdb)
        print(name, which, kb, date, version)
    return 0
