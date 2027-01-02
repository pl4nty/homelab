from contextlib import contextmanager

import pyghidra

from .common import BINS


def start():
    if not pyghidra.started():
        pyghidra.start()


@contextmanager
def analysed(name: str, which: str):
    """Open the old/new program from the project that `diff` analysed."""
    start()
    from ghidra.base.project import GhidraProject

    gpr = next((BINS / name / "proj").rglob("*.gpr"))
    project = GhidraProject.openProject(str(gpr.parent), gpr.stem, True)
    try:
        file = _find(project.getProjectData().getRootFolder(), f"{which}_{name}")
        yield project.openProgram(file.getParent().getPathname(), file.getName(), True)
    finally:
        project.close()


def _find(folder, prefix):
    for f in folder.getFiles():
        if f.getName().startswith(prefix):
            return f
    for sub in folder.getFolders():
        if found := _find(sub, prefix):
            return found
    return None
