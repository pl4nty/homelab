import asyncio
import gzip
import html
import ipaddress
import json
import os
import pickle
import re
import shutil
import subprocess
import sys
import tempfile
import time
import zlib
from functools import lru_cache
from pathlib import Path
from urllib.parse import urlsplit

import httpx2
import kconfiglib
import kernel_hardening_checker.checks as khc_checks
import kernel_hardening_checker.cli as khc_cli
import kernel_hardening_checker.engine as khc
from kconfiglib import (
    AND,
    BOOL,
    OR,
    TRI_TO_STR,
    TRISTATE,
    TYPE_TO_STR,
    Choice,
    expr_str,
    expr_value,
    split_expr,
    standard_sc_expr_str,
)
from nicegui import PageArguments, app, ui

DATA = Path(os.environ.get("KCONFIG_DATA", "/data"))
SOURCES = {
    "linux": {"name": "Linux", "repo": "https://github.com/gregkh/linux", "arch": "x86_64"},
    "rockchip": {
        "name": "Rockchip",
        "repo": "https://github.com/rockchip-linux/kernel",
        "arch": "arm64",
        "refs": ["develop-6.12", "develop-6.6", "develop-6.1"],
    },
    "spacemit-k3": {
        "name": "SpacemiT K3",
        "repo": "https://github.com/spacemit-com/linux",
        "arch": "riscv",
        "refs": ["k3/hmp-on-7.3"],
    },
    "spacemit-k1": {
        "name": "SpacemiT K1",
        "repo": "https://gitee.com/bianbu-linux/linux-6.6",
        "arch": "riscv",
        "refs": ["k1-bl-v2.2.y"],
    },
}
RELEASES = "https://www.kernel.org/releases.json"
SPARSE = ["/Makefile", "**/Kconfig*", "/scripts/", "/arch/*/configs/"]
SRCARCH = {"i386": "x86", "x86_64": "x86"}
TARGETS = {
    "arm": "arm-linux-gnueabi",
    "arm64": "aarch64-linux-gnu",
    "hexagon": "hexagon-linux-musl",
    "i386": "x86_64-linux-gnu",
    "loongarch": "loongarch64-linux-gnusf",
    "m68k": "m68k-linux-gnu",
    "mips": "mipsel-linux-gnu",
    "powerpc": "powerpc64le-linux-gnu",
    "riscv": "riscv64-linux-gnu",
    "s390": "s390x-linux-gnu",
    "sparc": "sparc64-linux-gnu",
    "um": "x86_64-linux-gnu",
    "x86_64": "x86_64-linux-gnu",
}
CLANG = subprocess.run(["clang", "--version"], capture_output=True, check=True).stdout
KEY = f"{zlib.crc32(Path(kconfiglib.__file__).read_bytes() + CLANG):08x}"
WORK = asyncio.Lock()
REF = re.compile(r"\w[\w./-]*")
REPO = re.compile(r"[\w-]+(\.[\w-]+)+(:[\w.-]+)+")
NUMBER = re.compile(r"-?(0x)?[0-9a-f]+", re.IGNORECASE)
ASSIGNMENT = re.compile(r"^(?:# )?CONFIG_(\w+)[= ](.*)", re.MULTILINE)
HEADER = "#\n# Automatically generated file; DO NOT EDIT.\n# {}\n#\n"
MAX_CONFIG = 4 << 20
KHC = "https://github.com/a13xp0p0v/kernel-hardening-checker"

sys.setrecursionlimit(10_000)


def natural(text):
    return [int(part) if part.isdigit() else part for part in re.split(r"(\d+)", text)]


def prompt(sc):
    return next((n.prompt[0] for n in sc.nodes if n.prompt), "")


def find(source):
    if REPO.fullmatch(source):
        path = source.replace(":", "/")
        return {
            "name": path.partition("/")[2],
            "repo": f"https://{path}",
            "arch": "arm64",
            "refs": ["HEAD"],
        }
    return SOURCES.get(source)


def label(source, ref):
    return f"{find(source)['name']} {ref.removeprefix('v')}"


def route(source, ref, arch):
    return f"/{source}/{ref.replace('/', ':')}/{arch}"


async def run(*cmd, **kwargs):
    proc = await asyncio.create_subprocess_exec(
        *cmd, stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.STDOUT, **kwargs
    )
    try:
        out = (await asyncio.wait_for(proc.communicate(), 300))[0].decode(errors="replace")
    finally:
        if proc.returncode is None:
            proc.kill()
    if proc.returncode:
        raise RuntimeError(out.strip()[-300:])
    return out


def evict():
    trees = sorted(DATA.glob("*/*/tree.json"), key=lambda p: p.parent.stat().st_mtime)
    for meta in trees[:-1]:
        usage = shutil.disk_usage(DATA)
        if usage.free > usage.total / 5:
            break
        shutil.rmtree(meta.parent)


async def fetch_tree(repo, ref, path):
    with tempfile.TemporaryDirectory(dir=DATA, ignore_cleanup_errors=True) as tmp:
        src = Path(tmp, "src")
        git = ("git", "-C", src)
        await run("git", "init", "-q", src)
        await run(*git, "sparse-checkout", "set", "--no-cone", *SPARSE)
        await run(*git, "fetch", "-q", "--depth=1", "--filter=blob:none", repo, ref)
        await run(*git, "checkout", "-q", "FETCH_HEAD")
        commit = (await run(*git, "rev-parse", "HEAD")).strip()
        if not any(src.glob("arch/*/Kconfig")):
            raise RuntimeError("no arch/*/Kconfig, so not a kernel tree")
        shutil.rmtree(src / ".git")
        version = re.findall(
            r"^(?:VERSION|PATCHLEVEL|SUBLEVEL) = (\d+)",
            (src / "Makefile").read_text(),
            re.MULTILINE,
        )
        Path(tmp, "tree.json").write_text(
            json.dumps({"commit": commit, "version": ".".join(version)})
        )
        shutil.rmtree(path, ignore_errors=True)
        path.parent.mkdir(exist_ok=True)
        os.rename(tmp, path)
    load_tree.cache_clear()
    evict()


async def get_tree(source, ref):
    path = DATA / source / ref.replace("/", ":")
    meta = path / "tree.json"

    def stale():
        if not meta.exists():
            return True
        return "refs" in find(source) and time.time() - meta.stat().st_mtime > 86400

    if stale():
        async with WORK:
            if stale():
                try:
                    await fetch_tree(find(source)["repo"], ref, path)
                except (RuntimeError, TimeoutError):
                    if not meta.exists():
                        raise
                    meta.touch()
    os.utime(path)
    dirs = sorted(p.parent.name for p in path.glob("src/arch/*/Kconfig"))
    return {
        "source": source,
        "ref": ref,
        "name": label(source, ref),
        "repo": find(source)["repo"],
        "path": path,
        "arches": [a for d in dirs for a in [k for k, v in SRCARCH.items() if v == d] or [d]],
        **json.loads(meta.read_text()),
    }


def pickled(tree, arch):
    return tree["path"] / f"{arch}.{KEY}.pickle.gz"


async def index(tree, arch):
    out = pickled(tree, arch)
    env = {
        "PATH": os.environ["PATH"],
        "srctree": str(tree["path"] / "src"),
        "ARCH": arch,
        "SRCARCH": SRCARCH.get(arch, arch),
        "SUBARCH": "x86_64",
        "HEADER_ARCH": "x86",
        "KERNELVERSION": tree["version"],
        "CC": f"clang --target={TARGETS.get(arch, TARGETS['x86_64'])} -fintegrated-as",
        "LD": "ld.lld",
        "AR": "llvm-ar",
        "NM": "llvm-nm",
        "OBJCOPY": "llvm-objcopy",
        "HOSTCC": "clang",
        "HOSTCXX": "clang++",
        "RUSTC": "rustc",
        "BINDGEN": "bindgen",
        "PAHOLE": "pahole",
    }
    if not out.exists():
        async with WORK:
            if not out.exists():
                await run(
                    sys.executable,
                    Path(__file__).with_name("index.py"),
                    out,
                    tree["path"] / f"{arch}.names",
                    env=env,
                    cwd=tempfile.gettempdir(),
                )
                for old in set(tree["path"].glob(f"{arch}.*.pickle.gz")) - {out}:
                    old.unlink()


@lru_cache(maxsize=4)
def load_tree(path):
    kconf = pickle.loads(gzip.decompress(path.read_bytes()))
    index = [
        (
            sym.name.lower(),
            f"{sym.name} {prompt(sym)}".lower(),
            "\n".join(n.help or "" for n in sym.nodes).lower(),
            sym,
        )
        for sym in kconf.unique_defined_syms
    ]
    return kconf, sorted(index, key=lambda entry: entry[0])


def load_text(kconf, text, replace=True):
    with tempfile.NamedTemporaryFile("w", suffix=".config") as f:
        f.write(text)
        f.flush()
        kconf.load_config(f.name, replace=replace)
    return len(kconf.missing_syms)


def decode(data):
    if data[:2] == b"\x1f\x8b":
        data = gzip.decompress(data)
    return data.decode(errors="replace")


def raw_url(url):
    parts = urlsplit(url.strip())
    m = parts.hostname == "github.com" and re.fullmatch(
        r"/([^/]+/[^/]+)/(?:blob|raw)/(.+)", parts.path
    )
    if m:
        return f"https://raw.githubusercontent.com/{m[1]}/{m[2]}"
    return parts._replace(path=parts.path.replace("/-/blob/", "/-/raw/")).geturl()


async def fetch(url):
    parts = urlsplit(url)
    if parts.scheme != "https" or not parts.hostname:
        raise ValueError("only https URLs are supported")
    addrs = await asyncio.get_running_loop().getaddrinfo(parts.hostname, parts.port or 443)
    if not all(ipaddress.ip_address(a[4][0]).is_global for a in addrs):
        raise ValueError(f"{parts.hostname} is not a public address")
    data = bytearray()
    async with httpx2.AsyncClient(timeout=20) as client, client.stream("GET", url) as res:
        res.raise_for_status()
        async for chunk in res.aiter_bytes():
            data += chunk
            if len(data) > MAX_CONFIG:
                raise ValueError("larger than 4 MiB")
    return decode(bytes(data))


async def releases():
    path = DATA / "releases.json"
    if not path.exists() or time.time() - path.stat().st_mtime > 3600:
        try:
            path.write_text(await fetch(RELEASES))
        except (OSError, ValueError, httpx2.HTTPError):
            if not path.exists():
                raise
            path.touch()
    return json.loads(path.read_text())


async def versions(source):
    if refs := find(source).get("refs"):
        return {ref: ref for ref in refs}
    return {
        f"v{r['version']}": f"{r['version']} {r['moniker']}"
        for r in (await releases())["releases"]
        if r["moniker"] != "linux-next"
    }


def harden(config, version):
    options = {f"CONFIG_{name}": value for name, value in ASSIGNMENT.findall(config)}
    arch = next((a for a in khc_cli.SUPPORTED_ARCHS if options.get(f"CONFIG_{a}") == "y"), None)
    checklist = []
    if not arch:
        return checklist
    khc_checks.add_kconfig_checks(checklist, arch)
    khc.populate_with_data(checklist, version, "version")
    khc.populate_with_data(checklist, options, "kconfig")
    for target in ("CONFIG_ARCH_MMAP_RND_BITS", "CONFIG_ARCH_MMAP_RND_COMPAT_BITS"):
        khc_cli.refine_check("json", checklist, options, target, f"{target}_MAX")
    khc.perform_checks(checklist)
    return checklist


def ok(check):
    return check.result.startswith("OK")


def check_names(check):
    if isinstance(check, khc.ComplexOptCheck):
        return [n for o in check.opts for n in check_names(o)]
    return [] if isinstance(check, khc.VersionCheck) else [check.name]


def expected(value):
    if value in ("is not set", "is present", "is not off"):
        return value
    if value.startswith("*") and value.endswith("*"):
        return f'contains "{html.escape(value[1:-1])}"'
    return f"= {html.escape(value)}"


def badge(sym):
    cls = f"v-{sym.str_value}" if sym.orig_type in (BOOL, TRISTATE) else "v-str"
    locked = "" if sym.visibility else " locked"
    return f'<span class="badge {cls}{locked}">{html.escape(sym.str_value or '""')}</span>'


def own(sym, cond):
    deps = [n.dep for n in sym.nodes]
    if cond in deps:
        return None
    return cond[1] if isinstance(cond, tuple) and cond[0] is AND and cond[2] in deps else cond


def section(title, body):
    if body:
        ui.label(title).classes("h3")
        ui.html("".join(body))


class Session:
    def __init__(self, tree, arch, refs, config_url):
        self.tree = tree
        self.arch = arch
        self.path = route(tree["source"], tree["ref"], arch)
        self.configs = tree["path"] / "src/arch" / SRCARCH.get(arch, arch) / "configs"
        self.state = app.storage.user.setdefault(self.path, {"base": "", "config": ""})

        with ui.row().classes("bar"):
            ui.label("Kconfig").classes("h1")
            ui.select(
                {k: v["name"] for k, v in SOURCES.items()}
                | {tree["source"]: find(tree["source"])["name"]},
                value=tree["source"],
                with_input=True,
                new_value_mode="add-unique",
                on_change=lambda e: home(e.value),
            ).tooltip("Or paste an https git repository URL")
            ui.select(
                {tree["ref"]: tree["ref"].removeprefix("v")} | refs,
                value=tree["ref"],
                with_input=True,
                new_value_mode="add-unique",
                on_change=lambda e: ui.navigate.to(route(tree["source"], e.value, arch)),
            ).tooltip("Or type any tag or branch")
            ui.select(
                tree["arches"],
                value=arch,
                on_change=lambda e: ui.navigate.to(route(tree["source"], tree["ref"], e.value)),
            )
            ui.label(f"{tree['version']} · {tree['commit'][:12]}")
        configs = sorted(
            str(p.relative_to(self.configs)) for p in self.configs.rglob("*") if p.is_file()
        )
        with ui.row().classes("bar"):
            ui.select(
                [c for c in configs if c.endswith("defconfig")],
                label="Start from defconfig",
                on_change=lambda e: self.pick(e, replace=True),
            ).classes("pick")
            ui.select(
                [c for c in configs if c.endswith(".config")],
                label="Add fragment",
                on_change=lambda e: self.pick(e, replace=False),
            ).classes("pick")
            upload = ui.upload(
                auto_upload=True, max_file_size=MAX_CONFIG, on_upload=self.upload
            ).classes("hidden")
            ui.button("Upload .config", on_click=lambda: upload.run_method("pickFiles")).props(
                "outline"
            )
            url = ui.input(placeholder="or a .config URL", value=config_url).classes("url")
            ui.button("Load URL", on_click=lambda: self.load_url(url.value)).props("outline")
            ui.space()
            ui.button("Hardening", on_click=lambda: ui.navigate.to(f"{self.path}/hardening")).props(
                "outline"
            )
            ui.button("Reset", on_click=lambda: self.apply("", "alldefconfig")).props(
                "outline"
            ).tooltip("Discard all changes")
            ui.button("Download defconfig", on_click=lambda: self.download(False)).props("outline")
            ui.button("Download .config", on_click=lambda: self.download(True)).props("unelevated")
        with ui.element("main"):
            with ui.element("nav"):
                self.search = ui.input(
                    placeholder="Search symbols, prompts and help", on_change=self.results.refresh
                ).props("clearable debounce=150")
                self.only_changed = ui.checkbox("Changed by you", on_change=self.results.refresh)
                self.results()
            with ui.element("section").classes("detail"):
                self.frame = ui.sub_pages(
                    {"/": self.overview, "/hardening": self.hardening, "/{name}": self.symbol}
                )

    def load(self):
        self.kconf, self.index = load_tree(pickled(self.tree, self.arch))
        load_text(self.kconf, self.state["config"])
        return self.kconf

    def save(self):
        self.state["config"] = self.kconf._min_config_contents("")
        self.results.refresh()
        self.frame.refresh()

    def changed(self):
        base, config = (set(ASSIGNMENT.findall(self.state[k])) for k in ("base", "config"))
        return {name for name, _ in base ^ config}

    def apply(self, text, name, replace=True):
        missing = load_text(self.load(), text, replace)
        if replace:
            self.state["base"] = self.kconf._min_config_contents("")
        self.save()
        ui.notify(f"Loaded {name}" + (f", {missing} symbols not in this tree" if missing else ""))

    def pick(self, e, replace):
        if e.value:
            self.apply((self.configs / e.value).read_text(), e.value, replace)
            e.sender.value = None

    async def upload(self, e):
        self.apply(decode(await e.file.read()), e.file.name)
        e.sender.reset()

    async def load_url(self, url):
        url = raw_url(url)
        try:
            text = await fetch(url)
        except (OSError, ValueError, httpx2.HTTPError) as err:
            ui.notify(f"Couldn't load {url}: {err}", type="negative")
        else:
            self.apply(text, url)

    def change(self, name, value):
        sym = self.load().syms[name]
        if (sym.unset_value() if value is None else sym.set_value(value)) is False:
            ui.notify(f"{value} is not a valid {TYPE_TO_STR[sym.orig_type]}", type="negative")
        self.save()

    def download(self, full):
        kconf = self.load()
        if full:
            ui.download.content(
                kconf._config_contents(HEADER.format(kconf.mainmenu_text)), ".config"
            )
        else:
            ui.download.content(kconf._min_config_contents(""), "defconfig")

    def checks(self):
        version = tuple(map(int, self.tree["version"].split(".")))
        return harden(self.kconf._config_contents(""), version)

    def link(self, sc):
        if sc.__class__ is Choice:
            return "&lt;choice&gt;"
        if sc.is_constant or (not sc.nodes and NUMBER.fullmatch(sc.name)):
            return f'<span class="const">{html.escape(standard_sc_expr_str(sc))}</span>'
        if not sc.nodes:
            return f'<span class="undef" title="Not defined in this tree">{sc.name}</span>'
        return f'<span class="ref"><a href="{self.path}/{sc.name}">{sc.name}</a>{badge(sc)}</span>'

    def expr(self, e):
        value = TRI_TO_STR[expr_value(e)]
        return (
            f'<div class="expr">{expr_str(e, self.link)} <b class="v-{value}">→ {value}</b></div>'
        )

    def when(self, sym, cond):
        cond = own(sym, cond)
        return "" if cond is None or cond is self.kconf.y else f" if {expr_str(cond, self.link)}"

    def pairs(self, sym, items, choose=False):
        out = []
        for target, cond in items:
            on = expr_value(cond) > 0
            cls = "pair" + ("" if on else " off") + (" chosen" if on and choose else "")
            choose = choose and not on
            out.append(
                f'<div class="{cls}">{expr_str(target, self.link)}{self.when(sym, cond)}</div>'
            )
        return out

    def check_html(self, check, nested=False):
        if isinstance(check, khc.VersionCheck):
            return (
                f'<span class="const">kernel &gt;= {".".join(map(str, check.ver_expected))}</span>'
            )
        if isinstance(check, khc.ComplexOptCheck):
            op = " || " if isinstance(check, khc.OR) else " &amp;&amp; "
            body = op.join(self.check_html(o, True) for o in check.opts)
            return f"({body})" if nested else body
        name = check.name.removeprefix("CONFIG_")
        sym = self.kconf.syms.get(name)
        ref = self.link(sym) if sym else f'<span class="undef">{name}</span>'
        return f"{ref} {expected(check.expected)}"

    def check_row(self, check):
        first = check
        while isinstance(first, khc.ComplexOptCheck):
            first = first.opts[0]
        why = " · ".join(html.escape(str(x)) for x in (first.decision, first.reason, check.result))
        cls, result = ("v-y", "OK") if ok(check) else ("v-fail", "FAIL")
        return (
            f'<div class="khc"><span class="badge {cls}">{result}</span>'
            f'<div><div class="expr">{self.check_html(check)}</div><div class="why">{why}</div></div></div>'
        )

    @ui.refreshable_method
    def results(self):
        self.load()
        changed = self.changed()
        q = (self.search.value or "").strip().lower().removeprefix("config_")
        words = q.split()
        hits = []
        for name, text, help_text, sym in self.index:
            if self.only_changed.value and sym.name not in changed:
                continue
            if not words or name == q:
                score = 0
            elif name.startswith(q):
                score = 1
            elif q in name:
                score = 2
            elif all(w in text for w in words):
                score = 3
            elif all(w in text or w in help_text for w in words):
                score = 4
            else:
                continue
            hits.append((score, sym))
        hits.sort(key=lambda h: h[0])
        rows = [
            f'<a class="hit" href="{self.path}/{s.name}"><code>{s.name}</code>{badge(s)}'
            f"<span>{html.escape(prompt(s))}</span></a>"
            for _, s in hits[:200]
        ]
        more = f"{len(hits) - 200} more" if len(hits) > 200 else "" if hits else "No matches"
        ui.html("".join(rows) + f'<p class="more">{more}</p>').classes("results")
        self.only_changed.text = f"Changed by you ({len(changed)})" if changed else "Changed by you"

    def overview(self):
        ui.label(
            f"{self.tree['name']} ({self.tree['version']}) for {self.arch}, {len(self.index):,} symbols."
        )
        ui.label(
            "Search for a symbol, pick a defconfig to start from, then download the .config or defconfig."
        )
        if self.arch not in TARGETS:
            ui.label(
                f"Clang can't target {self.arch}. Symbols that test the compiler use an x86_64 target."
            )

    def hardening(self):
        self.load()
        checks = self.checks()
        fails = sum(not ok(c) for c in checks)
        ui.label("Hardening").classes("h2")
        ui.link(f"kernel-hardening-checker {khc_cli.__version__}", KHC, new_tab=True)
        if not checks:
            ui.label(f"No checks for {self.arch}.")
            return
        with ui.row().classes("items-center"):
            ui.html(
                f'<span class="badge v-y">{len(checks) - fails} OK</span> <span class="badge v-fail">{fails} FAIL</span>'
            )
            ui.switch(
                "Failures only", value=True, on_change=lambda: rows.classes(toggle="failures")
            )
        rows = ui.html("".join(map(self.check_row, checks))).classes("failures")

    def symbol(self, name):
        kconf = self.load()
        sym = kconf.syms.get(name.removeprefix("CONFIG_"))
        if not sym or not sym.nodes:
            ui.label(f"{name} is not defined in {self.tree['name']} {self.arch}").classes("note")
            return
        settable = bool(sym.visibility)
        with ui.row().classes("items-center"):
            ui.label(f"CONFIG_{sym.name}").classes("h2")
            ui.html(badge(sym))
            ui.label(TYPE_TO_STR[sym.orig_type] or "untyped").classes("type")
            if sym.name in self.changed():
                ui.label("changed").classes("type changed")
            if sym.is_transitional:
                ui.label("transitional").classes("type")
        ui.label(prompt(sym) or "(no prompt: set only by defaults, select or imply)").classes(
            "prompt"
        )
        with ui.row().classes("items-center"):
            if sym.orig_type in (BOOL, TRISTATE):
                for v in (0, 2) if sym.type == BOOL else (0, 1, 2):
                    ui.button(TRI_TO_STR[v], on_click=lambda v=v: self.change(sym.name, v)).props(
                        f"{'unelevated' if sym.tri_value == v else 'outline'} dense"
                    ).classes(f"v-{TRI_TO_STR[v]}").set_enabled(v in sym.assignable)
            else:
                value = ui.input(value=sym.str_value)
                value.set_enabled(settable)
                ui.button("Set", on_click=lambda: self.change(sym.name, value.value)).set_enabled(
                    settable
                )
            ui.button("Unset", on_click=lambda: self.change(sym.name, None)).props(
                "flat"
            ).set_enabled(sym.user_value is not None)
        if not settable:
            ui.label("Not user-settable now: no prompt is visible.").classes("note")
        source = f"{self.tree['repo']}/blob/{self.tree['commit']}"
        with ui.row().classes("where"):
            for n in sym.nodes:
                ui.link(
                    f"{n.filename}:{n.linenr}", f"{source}/{n.filename}#L{n.linenr}", new_tab=True
                )
        section(
            "Help", [f'<pre class="help">{html.escape(n.help)}</pre>' for n in sym.nodes if n.help]
        )
        section("Depends on", [] if sym.direct_dep is kconf.y else [self.expr(sym.direct_dep)])
        section(
            "Prompt visible if",
            [
                self.expr(c)
                for n in sym.nodes
                if n.prompt and (c := own(sym, n.prompt[1])) is not None
            ],
        )
        if choice := sym.choice:
            section(
                f"Choice: {prompt(choice) or choice.name or ''}",
                [
                    f'<div class="pair{" chosen" if choice.selection is s else ""}">{self.link(s)}</div>'
                    for s in choice.syms
                ],
            )
        for title, dep in (("Selected by", sym.rev_dep), ("Implied by", sym.weak_rev_dep)):
            terms = (
                [] if dep is kconf.n else sorted(split_expr(dep, OR), key=expr_value, reverse=True)
            )
            section(title, [self.expr(t) for t in terms])
        section("Defaults", self.pairs(sym, sym.defaults, choose=True))
        section(
            "Range",
            [
                f'<div class="pair{"" if expr_value(c) else " off"}">'
                f"{self.link(lo)} – {self.link(hi)}{self.when(sym, c)}</div>"
                for lo, hi, c in sym.ranges
            ],
        )
        section("Selects", self.pairs(sym, sym.selects))
        section("Implies", self.pairs(sym, sym.implies))
        section(
            "Hardening",
            [self.check_row(c) for c in self.checks() if f"CONFIG_{sym.name}" in check_names(c)],
        )
        have = {}
        for names in DATA.glob("*/*/*.names"):
            have.setdefault(names.parent, {})[names.stem] = f"\n{sym.name}\n" in names.read_text()
        section(
            "Available in",
            [
                f'<div class="trees"><strong>{label(tree.parent.name, tree.name.replace(":", "/"))}</strong>'
                + "".join(
                    f'<a class="chip{" here" if tree == self.tree["path"] and a == self.arch else ""}" href="/{tree.relative_to(DATA)}/{a}/{sym.name}">{a}</a>'
                    if found
                    else f'<span class="chip missing">{a}</span>'
                    for a, found in sorted(arches.items())
                )
                + "</div>"
                for tree, arches in sorted(have.items(), key=lambda item: natural(str(item[0])))
                if find(tree.parent.name)
            ],
        )


async def home(source: str = "linux"):
    source = (
        source.removeprefix("https://").removesuffix("/").removesuffix(".git").replace("/", ":")
    )
    if not find(source):
        ui.notify(f"{source} is not an https git repository URL", type="negative")
        return
    refs = find(source).get("refs") or [f"v{(await releases())['latest_stable']['version']}"]
    ui.navigate.to(route(source, refs[0], find(source)["arch"]))


async def shell(source: str, ref: str, arch: str, args: PageArguments):
    ref = ref.replace(":", "/")
    if not find(source) or not REF.fullmatch(ref):
        await home()
        return
    if source == "linux" and ref[0].isdigit():
        ui.navigate.to(route(source, f"v{ref}", arch) + args.remaining_path)
        return
    status = ui.label(f"Fetching {label(source, ref)}…").classes("status")
    try:
        tree = await get_tree(source, ref)
        if arch not in tree["arches"]:
            default = find(source)["arch"]
            ui.navigate.to(
                route(source, ref, default if default in tree["arches"] else tree["arches"][0])
            )
            return
        status.text = f"Indexing {tree['name']} for {arch}…"
        await index(tree, arch)
    except (OSError, RuntimeError, TimeoutError) as err:
        status.text = f"Couldn't load {label(source, ref)}: {err or 'timed out'}"
        ui.link("Back to Linux", "/").classes("status")
        return
    status.delete()
    config_url = args.query_parameters.get("config", "")
    session = Session(tree, arch, await versions(source), config_url)
    if config_url:
        ui.navigate.history.replace(args.path + args.remaining_path)
        await session.load_url(config_url)


def root():
    ui.dark_mode(None)
    ui.sub_pages({"/": home, "/{source}/{ref}/{arch}": shell}, show_404=False)


app.colors(primary="#2e7d32")
ui.add_css(Path(__file__).with_name("style.css"), shared=True)
ui.button.default_props("no-caps")
ui.input.default_props("dense outlined")
ui.select.default_props("dense outlined")
ui.run(
    root,
    title="Kconfig",
    favicon="🐧",
    show=False,
    reload=False,
    storage_secret=os.urandom(16).hex(),
)
