import json
import os
import subprocess

import pefile

from .common import BINS, SYMSTORE, binary, code_sections

NOISE = ("~", "operator", "<lambda", "WPP_", "_tlg", "dtor$", "catch$", "Unwind")


def code_changed(name: str) -> bool | None:
    """Whether any executable section differs, or None if a build is missing."""
    old, new = binary(name, "old"), binary(name, "new")
    if not (old.exists() and new.exists()):
        return None

    def sections(path):
        pe = pefile.PE(path, fast_load=True)
        return {s.Name.rstrip(b"\0"): s.get_data() for s in code_sections(pe)}

    return sections(old) != sections(new)


def ghidriff(name: str) -> int:
    d = BINS / name
    with open(d / "ghidriff.log", "w") as log:
        return subprocess.run(
            [
                "ghidriff",
                "--symbols-path",
                str(SYMSTORE),
                "--max-ram-percent",
                os.environ.get("MAX_RAM_PERCENT", "30"),
                "--project-location",
                str(d / "proj"),
                "-o",
                str(d / "diff"),
                f"old_{name}",
                f"new_{name}",
            ],
            cwd=d,
            stdout=log,
            stderr=subprocess.STDOUT,
            check=False,
        ).returncode


def summary(name: str):
    result = next((BINS / name / "diff" / "json").glob("*.ghidriff.json"), None)
    if result is None:
        print(name, "(no diff yet)")
        return
    d = json.loads(result.read_text())
    s, funcs = d["stats"], d["functions"]
    print(
        f"== {name}: added {s['added_funcs_len']} deleted {s['deleted_funcs_len']}"
        f" code-changed {s['matched_funcs_with_code_changes_len']}"
    )
    for f in funcs["modified"]:
        if "code" in f.get("diff_type", []):
            print("   M", f["old"]["fullname"][:120], round(f.get("ratio", 0), 2))
    for f in funcs["added"]:
        if not any(x in f["name"] for x in NOISE):
            print("   +", f["fullname"][:120])
    for f in funcs["deleted"]:
        print("   -", f["fullname"][:120])
    for kind in ("added", "deleted"):
        if strings := [x["name"] for x in d["strings"][kind]]:
            print(f"   strings {kind}", strings[:15])


def function(name: str, heading: str):
    """Print the diff block that ghidriff wrote under `## <heading>`."""
    report = next((BINS / name / "diff").glob("*.ghidriff.md"))
    inside = in_diff = False
    for line in report.read_text().splitlines():
        if line == f"## {heading}":
            inside = True
        elif inside and line.startswith("## "):
            break
        elif inside and line.startswith("```diff"):
            in_diff = True
        if inside and in_diff:
            print(line)
            if line == "```":
                in_diff = False
