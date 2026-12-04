import base64
import glob
import json
import os
import re
import sys
import time

PART = re.compile(r"part (\d+)/(\d+) of (.+?)\r?\n([A-Za-z0-9+/=]+)")


def scan(value, path, parts):
    if isinstance(value, dict):
        for v in value.values():
            scan(v, path, parts)
    elif isinstance(value, list):
        for v in value:
            scan(v, path, parts)
    elif isinstance(value, str):
        if value.startswith("{"):
            try:
                scan(json.loads(value), path, parts)
                return
            except ValueError:
                pass
        for m in PART.finditer(value):
            if m.group(3).lower() == path.lower():
                parts[int(m.group(1))] = m.group(4)
                parts["total"] = int(m.group(2))


def main(path, out):
    parts = {}
    transcripts = glob.glob(os.path.expanduser("~/.claude/projects/**/*.jsonl"), recursive=True)
    for f in sorted(transcripts, key=os.path.getmtime, reverse=True):
        if time.time() - os.path.getmtime(f) > 86400:
            break
        with open(f, encoding="utf-8", errors="replace") as fh:
            for line in fh:
                if "part " in line:
                    try:
                        scan(json.loads(line), path, parts)
                    except ValueError:
                        pass
        if parts and len(parts) - 1 == parts["total"]:
            break
    total = parts.get("total", 0)
    missing = [i for i in range(1, total + 1) if i not in parts]
    if not total or missing:
        sys.exit(f"missing parts {missing or 'all'} of {path}; run pull for them first")
    data = base64.b64decode("".join(parts[i] for i in range(1, total + 1)))
    with open(out, "wb") as fh:
        fh.write(data)
    print(f"{out} {len(data)} bytes from {total} parts")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
