import gzip
import pickle
import sys
import threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import kconfiglib

sys.setrecursionlimit(1_000_000)
threading.stack_size(1 << 30)

out, names = map(Path, sys.argv[1:])
kconf = kconfiglib.Kconfig("Kconfig", warn=False)
kconf._readline = None
with ThreadPoolExecutor(1) as deep_stack:
    data = deep_stack.submit(pickle.dumps, kconf).result()
names.write_text("\n".join(["", *(s.name for s in kconf.unique_defined_syms), ""]))
tmp = out.with_suffix(".tmp")
tmp.write_bytes(gzip.compress(data))
tmp.rename(out)
