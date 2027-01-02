import bisect
import itertools
import re

import capstone
import pefile

from . import ghidra
from .common import binary, code_sections, pdb_path, publics


def callers(name: str, which: str, pattern: re.Pattern, depth: int):
    with ghidra.analysed(name, which) as prog:
        functions = prog.getFunctionManager()
        refs = prog.getReferenceManager()
        symbols = prog.getSymbolTable()

        def walk(fn, d, seen, indent):
            if d == 0:
                return
            to = list(refs.getReferencesTo(fn.getEntryPoint()))
            if fn.isExternal():
                for thunk in fn.getFunctionThunkAddresses(True) or []:
                    to += refs.getReferencesTo(thunk)
                for r in fn.getSymbol().getReferences():
                    to += [*refs.getReferencesTo(r.getFromAddress()), r]
            for r in to:
                caller = functions.getFunctionContaining(r.getFromAddress())
                if caller is None:
                    # data reference, usually a vtable: name the nearest preceding symbol
                    addr, steps = r.getFromAddress(), 0
                    sym = symbols.getPrimarySymbol(addr)
                    while sym is None and steps < 200:
                        addr, steps = addr.subtract(8), steps + 1
                        sym = symbols.getPrimarySymbol(addr)
                    near = sym.getName(True) if sym else "?"
                    print(
                        "  " * indent + f"<- DATA {r.getFromAddress()} near {near} +{steps * 8:#x}"
                    )
                elif caller not in seen:
                    seen.add(caller)
                    print("  " * indent + "<- " + caller.getName(True))
                    walk(caller, d - 1, seen, indent + 1)

        for fn in itertools.chain(functions.getFunctions(True), functions.getExternalFunctions()):
            if pattern.search(fn.getName(True)):
                print("FN", fn.getName(True), fn.getEntryPoint())
                walk(fn, depth, set(), 1)


def strings(name: str, which: str, pattern: re.Pattern, depth: int):
    with ghidra.analysed(name, which) as prog:
        from ghidra.program.util import DefinedStringIterator

        functions = prog.getFunctionManager()

        def walk(fn, d, seen, indent):
            if d == 0:
                return
            for caller in fn.getCallingFunctions(None):
                if caller not in seen:
                    seen.add(caller)
                    print("  " * indent + "<- " + caller.getName(True))
                    walk(caller, d - 1, seen, indent + 1)

        for s in DefinedStringIterator.forProgram(prog):
            value = str(s.getValue())
            if not pattern.search(value):
                continue
            print("STRING", repr(value[:100]), s.getAddress())
            for r in prog.getReferenceManager().getReferencesTo(s.getAddress()):
                if fn := functions.getFunctionContaining(r.getFromAddress()):
                    print("  in", fn.getName(True))
                    walk(fn, depth, set(), 2)


def displacement(name: str, which: str, disp: int):
    """Functions with a register-relative operand at `disp`, e.g. a struct field offset."""
    pe = pefile.PE(binary(name, which), fast_load=True)
    funcs = sorted((rva, n) for rva, n, is_func in publics(pe, pdb_path(pe)) if is_func)
    starts = [rva for rva, _ in funcs]
    image = pe.get_memory_mapped_image()
    base = pe.OPTIONAL_HEADER.ImageBase
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_64)
    needle = disp.to_bytes(4, "little")
    hits = {}
    for s in code_sections(pe):
        va = s.VirtualAddress
        data = image[va : va + s.Misc_VirtualSize]
        i = data.find(needle)
        while i != -1:
            # the disp32 sits 2-4 bytes into the instruction (opcode, ModRM, optional REX/SIB)
            for back in (2, 3, 4):
                start = i - back
                if start < 0:
                    continue
                for ins in md.disasm(data[start : start + 15], base + va + start, 1):
                    if ins.size >= back + 4 and hex(disp) in ins.op_str and "[r" in ins.op_str:
                        k = bisect.bisect_right(starts, va + start) - 1
                        fn = funcs[k][1] if k >= 0 else "?"
                        hits.setdefault(fn, set()).add(f"{ins.mnemonic} {ins.op_str}")
            i = data.find(needle, i + 1)
    for fn, ops in sorted(hits.items()):
        print(fn[:90], "|", "; ".join(sorted(ops))[:160])
