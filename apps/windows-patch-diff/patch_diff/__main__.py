import argparse
import json
import re
import urllib.request
from pathlib import Path

from . import decompile, diff, features, fetch, xrefs
from .common import BINS, WORK, binary, undname

CVRF = "https://api.msrc.microsoft.com/cvrf/v3.0/cvrf"
COMPONENTS = json.loads((Path(__file__).parent / "components.json").read_text())
FIXES = WORK / "fixes.json"


def cves(args):
    req = urllib.request.Request(f"{CVRF}/{args.month}", headers={"Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=120) as r:
        doc = json.load(r)
    for v in doc["Vulnerability"]:
        tags = [n["Value"] for n in v.get("Notes", []) if n.get("Type") == 7]
        component = tags[0] if tags else ""
        binaries = COMPONENTS.get(component)
        print(v["CVE"], component, " ".join(binaries) if binaries is not None else "?", sep="\t")


def fetch_builds(args):
    for name in args.names:
        fetch.fetch(name, args.release, args.os)


def changed(args):
    for name in args.names:
        state = diff.code_changed(name)
        print(name, {None: "missing", True: "code changed", False: "same code"}[state])


def run_diff(args):
    for name in args.names:
        print(name, "exit", diff.ghidriff(name))


def summary(args):
    for name in args.names:
        diff.summary(name)


def function(args):
    diff.function(args.name, args.heading)


def new_features(args):
    for name in args.names:
        if (found := features.new_features(name)) is None:
            print(name, "no PDB")
            continue
        added, removed = found
        print(name, f"+{len(added)} -{len(removed)}", " ".join(added))


def fixes(args):
    saved = json.loads(FIXES.read_text()) if FIXES.exists() else {}
    for name in args.names or sorted(p.name for p in BINS.iterdir()):
        if not (binary(name, "old").exists() and binary(name, "new").exists()):
            continue
        saved[name] = features.fix_sites(name)
        names = undname(sorted({n for v in saved[name].values() for n in v}))
        print(f"== {name}: new features {len(saved[name])}")
        for fid, funcs in saved[name].items():
            print(
                f"  F{fid}: " + (" | ".join(names.get(n, n) for n in funcs) or "(no direct refs)")
            )
    FIXES.write_text(json.dumps(saved))


def index(args):
    print(features.index(), "binaries indexed")


def propagation(args):
    fixed = {}
    for name, sites in json.loads(FIXES.read_text()).items():
        for funcs in sites.values():
            for fn in funcs:
                fixed.setdefault(fn, set()).add(name)
    features.propagation(fixed)


def decompile_functions(args):
    patterns = [re.compile(p) for p in args.patterns]
    (decompile.quick if args.quick else decompile.analysed)(args.name, args.which, patterns)


def callers(args):
    xrefs.callers(args.name, args.which, re.compile(args.pattern), args.depth)


def strings(args):
    xrefs.strings(args.name, args.which, re.compile(args.pattern), args.depth)


def displacement(args):
    xrefs.displacement(args.name, args.which, int(args.disp, 16))


def main():
    parser = argparse.ArgumentParser(prog="patch-diff")
    sub = parser.add_subparsers(required=True)

    def command(name, fn, description, *args):
        p = sub.add_parser(name, help=description)
        p.set_defaults(fn=fn)
        for flags, options in args:
            p.add_argument(*flags, **options)

    names = (["names"], {"nargs": "+", "metavar": "name"})
    target = [(["name"], {}), (["which"], {"choices": ["old", "new"]})]
    command("cves", cves, "list a month's CVEs with component and binaries", (["month"], {}))
    command(
        "fetch",
        fetch_builds,
        "download a release's build and the one before it, with PDBs",
        (["release"], {"help": "release date, e.g. 2026-12-08"}),
        names,
        (["--os"], {"default": "11-24H2"}),
    )
    command("changed", changed, "compare executable sections without Ghidra", names)
    command("diff", run_diff, "run ghidriff (about 2 minutes per MB)", names)
    command("summary", summary, "list changed, added and deleted functions", names)
    command("function", function, "print one function's diff", (["name"], {}), (["heading"], {}))
    command("features", new_features, "list feature flags the new build added", names)
    command(
        "fixes",
        fixes,
        "find the functions that check each new feature flag",
        (["names"], {"nargs": "*", "metavar": "name"}),
    )
    command("index", index, "index the publics of every new build, for propagation")
    command("propagation", propagation, "list fixed functions that also exist in unfixed binaries")
    command(
        "decompile",
        decompile_functions,
        "decompile functions by regex",
        *target,
        (["patterns"], {"nargs": "+", "metavar": "pattern"}),
        (["--quick"], {"action": "store_true", "help": "skip analysis, match PDB publics"}),
    )
    command(
        "callers",
        callers,
        "show the call tree into functions",
        *target,
        (["pattern"], {}),
        (["--depth"], {"type": int, "default": 3}),
    )
    command(
        "strings",
        strings,
        "show functions that use matching strings",
        *target,
        (["pattern"], {}),
        (["--depth"], {"type": int, "default": 2}),
    )
    command(
        "displacement", displacement, "find operands at a struct offset", *target, (["disp"], {})
    )

    args = parser.parse_args()
    args.fn(args)


if __name__ == "__main__":
    main()
