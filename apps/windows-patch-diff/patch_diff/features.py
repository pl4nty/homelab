"""Locate fixes through the WIL feature flags that Microsoft adds around most patches."""

import bisect
import json
import re
import struct
from collections import defaultdict

import pefile

from .common import BINS, FEATURE_ID, WORK, binary, code_sections, pdb_path, publics, undname

PDB_FEATURE = re.compile(rb"(?:Feature_|__WilFeatureTraits_Feature_)(\d{5,})")
# ModRM bytes with mod=00 rm=101: rip-relative operand
RIP_MODRM = {0x05, 0x0D, 0x15, 0x1D, 0x25, 0x2D, 0x35, 0x3D}
NOISE = re.compile(
    r"wil_details|RoInitialize|WPP_|Tlg|tlg|Telemetry|__security|_guard|memset|DllMain"
    r"|DriverEntry|wWinMain|ServiceShutdown|ReportUsage|alloca|IsolationAware|basic_ostream"
    r"|unique_storage|_Init_locks|shared_data"
)
INDEX = WORK / "publics.json"


def new_features(name: str) -> tuple[list[str], list[str]] | None:
    """Feature IDs added and removed between the old and new PDB, from a raw byte scan."""
    found = []
    for which in ("old", "new"):
        pdb = pdb_path(pefile.PE(binary(name, which), fast_load=True))
        if not pdb or not pdb.exists():
            return None
        found.append({m.decode() for m in PDB_FEATURE.findall(pdb.read_bytes())})
    old, new = found
    return sorted(new - old), sorted(old - new)


def fix_sites(name: str) -> dict[str, list[str]]:
    """Map each new feature ID to the (mangled) functions that call or read it."""
    pe_new = pefile.PE(binary(name, "new"), fast_load=True)
    pe_old = pefile.PE(binary(name, "old"), fast_load=True)
    pub_new = publics(pe_new, pdb_path(pe_new))
    old_ids = {i for _, n, _ in publics(pe_old, pdb_path(pe_old)) for i in FEATURE_ID.findall(n)}
    targets = {}
    for rva, n, _ in pub_new:
        ids = [i for i in FEATURE_ID.findall(n) if i not in old_ids]
        if ids:
            targets[rva] = ids[0]
    funcs = sorted((rva, n) for rva, n, is_func in pub_new if is_func)
    starts = [rva for rva, _ in funcs]

    sites = defaultdict(set)
    image = pe_new.get_memory_mapped_image()
    for s in code_sections(pe_new):
        base = s.VirtualAddress
        data = image[base : base + s.Misc_VirtualSize]
        for i in range(len(data) - 5):
            if data[i] in (0xE8, 0xE9):  # call/jmp rel32
                t = base + i + 5 + struct.unpack_from("<i", data, i + 1)[0]
                if t in targets:
                    sites[targets[t]].add(base + i)
            if i and data[i - 1] in RIP_MODRM:
                disp = struct.unpack_from("<i", data, i)[0]
                for end in (4, 5, 8):  # bytes from disp32 to the end of the instruction
                    if (t := base + i + end + disp) in targets:
                        sites[targets[t]].add(base + i)

    callers = defaultdict(set)
    for fid, addrs in sites.items():
        for a in addrs:
            k = bisect.bisect_right(starts, a) - 1
            if k >= 0 and not FEATURE_ID.search(funcs[k][1]):
                callers[fid].add(funcs[k][1])
    return {fid: sorted(callers.get(fid, ())) for fid in sorted(set(targets.values()))}


def index():
    """Save the function publics of every downloaded new build, for `propagation`."""
    idx = {}
    for d in sorted(BINS.iterdir()):
        path = binary(d.name, "new")
        if not path.exists():
            continue
        pe = pefile.PE(path, fast_load=True)
        pdb = pdb_path(pe)
        if pdb and pdb.exists():
            idx[d.name] = sorted({n for _, n, is_func in publics(pe, pdb) if is_func})
    INDEX.write_text(json.dumps(idx))
    return len(idx)


def propagation(fixed: dict[str, set[str]]):
    """Fixed functions that also exist in binaries the release didn't fix (library copies)."""
    idx = {b: set(s) for b, s in json.loads(INDEX.read_text()).items()}
    found = []
    for fn, bins in fixed.items():
        others = [b for b, s in idx.items() if fn in s and b not in bins]
        if others:
            found.append((fn, sorted(bins), others))
    names = undname([fn for fn, _, _ in found])
    for fn, bins, others in sorted(found, key=lambda f: names.get(f[0], f[0])):
        fn = names.get(fn, fn)
        if not NOISE.search(fn):
            print(f"{fn[:110]}\n    fixed in: {','.join(bins)}\n    also in : {','.join(others)}")
