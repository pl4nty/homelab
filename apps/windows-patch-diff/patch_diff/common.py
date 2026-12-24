import os
import re
import subprocess
from pathlib import Path

import pefile

WORK = Path(os.environ.get("PATCH_DIFF_WORK", "/work"))
BINS = WORK / "bins"
SYMSTORE = WORK / "symstore"
FEATURE_ID = re.compile(r"Feature_(\d{5,})")
PUBLIC = re.compile(r"S_PUB32 \[size = \d+\] `(.*)`\n\s+flags = ([^,]*), addr = (\d+):(\d+)")


def binary(name: str, which: str) -> Path:
    return BINS / name / f"{which}_{name}"


def pdb_key(pe: pefile.PE) -> tuple[str, str] | None:
    pe.parse_data_directories(directories=[pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_DEBUG"]])
    for debug in getattr(pe, "DIRECTORY_ENTRY_DEBUG", []):
        e = debug.entry
        if hasattr(e, "PdbFileName"):
            pdb = e.PdbFileName.rstrip(b"\0").decode().split("\\")[-1]
            guid = (
                f"{e.Signature_Data1:08X}{e.Signature_Data2:04X}{e.Signature_Data3:04X}"
                f"{e.Signature_Data4:02X}{e.Signature_Data5:02X}{e.Signature_Data6.hex().upper()}"
            )
            return pdb, f"{guid}{e.Age:X}"
    return None


def pdb_path(pe: pefile.PE) -> Path | None:
    key = pdb_key(pe)
    return SYMSTORE / key[0] / key[1] / key[0] if key else None


def publics(pe: pefile.PE, pdb: Path) -> list[tuple[int, str, bool]]:
    """(rva, mangled name, is function) for each S_PUB32 in the PDB."""
    out = subprocess.run(
        ["llvm-pdbutil", "dump", "--publics", str(pdb)],
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    res = []
    for m in PUBLIC.finditer(out):
        name, flags, section, offset = m.group(1), m.group(2), int(m.group(3)), int(m.group(4))
        if 1 <= section <= len(pe.sections):
            res.append(
                (pe.sections[section - 1].VirtualAddress + offset, name, "function" in flags)
            )
    return res


def undname(names: list[str]) -> dict[str, str]:
    if not names:
        return {}
    lines = subprocess.run(
        [
            "llvm-undname",
            "--no-calling-conv",
            "--no-access-specifier",
            "--no-return-type",
            "--no-member-type",
        ],
        input="\n".join(names),
        capture_output=True,
        text=True,
        check=False,
    ).stdout.split("\n")
    wanted = set(names)
    return {lines[i]: lines[i + 1] for i in range(len(lines) - 1) if lines[i] in wanted}


def code_sections(pe: pefile.PE):
    for s in pe.sections:
        if s.Characteristics & pefile.SECTION_CHARACTERISTICS["IMAGE_SCN_MEM_EXECUTE"]:
            yield s
