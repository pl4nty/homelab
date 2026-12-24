import re
import shutil
import tempfile

import pefile

from . import ghidra
from .common import binary, pdb_path, publics

MAX_TARGETS = 12


def analysed(name: str, which: str, patterns: list[re.Pattern]):
    """Decompile matching functions from the project that `diff` analysed."""
    with ghidra.analysed(name, which) as prog:
        from ghidra.app.decompiler import DecompInterface
        from ghidra.util.task import ConsoleTaskMonitor

        di = DecompInterface()
        di.openProgram(prog)
        for fn in prog.getFunctionManager().getFunctions(True):
            full = fn.getName(True)
            if any(p.search(full) for p in patterns):
                _print(
                    full, fn.getEntryPoint(), di.decompileFunction(fn, 120, ConsoleTaskMonitor())
                )


def quick(name: str, which: str, patterns: list[re.Pattern]):
    """Decompile matching PDB publics without auto-analysis: seconds instead of an hour."""
    path = binary(name, which)
    pe = pefile.PE(path, fast_load=True)
    base = pe.OPTIONAL_HEADER.ImageBase
    pubs = [(rva, n) for rva, n, is_func in publics(pe, pdb_path(pe)) if is_func]
    targets = [(rva, n) for rva, n in pubs if any(p.search(n) for p in patterns)][:MAX_TARGETS]
    if not targets:
        print("no match")
        return

    ghidra.start()
    from ghidra.app.cmd.disassemble import DisassembleCommand
    from ghidra.app.cmd.function import CreateFunctionCmd
    from ghidra.app.decompiler import DecompInterface
    from ghidra.base.project import GhidraProject
    from ghidra.program.model.symbol import SourceType
    from ghidra.util.exception import InvalidInputException
    from ghidra.util.task import ConsoleTaskMonitor
    from java.io import File

    tmp = tempfile.mkdtemp()
    project = GhidraProject.createProject(tmp, "quick", True)
    try:
        prog = project.importProgram(File(str(path)))
        space = prog.getAddressFactory().getDefaultAddressSpace()
        functions = prog.getFunctionManager()
        mon = ConsoleTaskMonitor()

        def create(addr):
            DisassembleCommand(addr, None, True).applyTo(prog, mon)
            CreateFunctionCmd(addr).applyTo(prog, mon)

        tx = prog.startTransaction("quick")
        symbols = prog.getSymbolTable()
        for rva, n in pubs:
            try:
                symbols.createLabel(space.getAddress(base + rva), n[:200], SourceType.IMPORTED)
            except InvalidInputException:
                pass
        for rva, _ in targets:
            create(space.getAddress(base + rva))
        # callees need functions too, or the decompiler names them func_0x...
        for rva, _ in targets:
            if fn := functions.getFunctionAt(space.getAddress(base + rva)):
                for ins in prog.getListing().getInstructions(fn.getBody(), True):
                    if ins.getFlowType().isCall():
                        for t in ins.getFlows():
                            if functions.getFunctionAt(t) is None:
                                create(t)
        prog.endTransaction(tx, True)

        di = DecompInterface()
        di.openProgram(prog)
        for rva, n in targets:
            addr = space.getAddress(base + rva)
            _print(n, addr, di.decompileFunction(functions.getFunctionAt(addr), 180, mon))
    finally:
        project.close()
        shutil.rmtree(tmp, ignore_errors=True)


def _print(name, addr, result):
    print(f"//==== {name} @ {addr}")
    if result.decompileCompleted():
        print(result.getDecompiledFunction().getC())
    else:
        print("// decompile failed:", result.getErrorMessage())
