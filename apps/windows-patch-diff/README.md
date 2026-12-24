# windows-patch-diff

Find what a Windows Patch Tuesday release changed, function by function. Builds come from [Winbindex](https://winbindex.m417z.com) and the Microsoft symbol server, and diffs from [ghidriff](https://github.com/clearbluejar/ghidriff) on Ghidra.

Most fixes now ship behind a new WIL feature flag (`Feature_<id>`), so `features` and `fixes` find the patched functions in seconds by scanning for references to the new flags, without a Ghidra diff.

## Quick start

1. `docker run --rm -v $PWD/work:/work ghcr.io/pl4nty/windows-patch-diff cves 2026-Dec` lists each CVE with its component and the binaries it maps to.
2. `fetch 2026-12-08 cabinet.dll` downloads that release's build, the build before it and both PDBs to `/work/bins/cabinet.dll`.
3. `fixes cabinet.dll` prints each new feature flag with the functions that check it.
4. `decompile cabinet.dll new --quick FDIReadPSZ` decompiles a function without auto-analysis.
5. `diff cabinet.dll`, then `summary cabinet.dll` and `function cabinet.dll FDIReadPSZ`, for the full ghidriff diff.

## Commands

- `changed` compares executable sections, to skip binaries that were only re-signed.
- `features` lists feature flags added and removed between the PDBs.
- `index` then `propagation` lists fixed functions that also exist in binaries the release didn't change, such as statically linked library copies.
- `callers` and `strings` walk call trees in the analysed project from `diff`.
- `displacement` finds register-relative operands at a struct offset (disp32 only, so offsets above 0x7f).

`PATCH_DIFF_WORK` moves the work directory and `MAX_RAM_PERCENT` sets the ghidriff JVM heap.

## Limits

- amd64 builds only, and `--os` takes Winbindex version names (default `11-24H2`).
- The component map in `patch_diff/components.json` is hand-written and prints `?` for unmapped components.
- ghidriff takes about 2 minutes per MB of binary.

## PoCs

`poc/wof-lzx` checks whether wof.sys accepts an LZX block whose last match runs past the 32 KiB chunk end, the input that the December 2026 cabinet.dll `decode_data` fix rejects. wof.sys has its own copy of `decode_data`, and `propagation` flags it.

1. `python lzxgen.py chunk.bin` writes the block (`ctrl` as a second argument writes a control block that ends on the boundary).
2. Detach the filter as admin with `fltmc detach Wof C:`, since wof.sys blocks writes to `WofCompressedData`.
3. Build `wt.exe` with the .NET Framework's `csc wt.cs`. `wt make <file> <base64 chunk>` writes the stream and the WOF reparse point. Attach the filter again with `fltmc attach Wof C:`.
4. `wt read <file>` reads the file through wof.sys.

wof.sys returns `ERROR_GEN_FAILURE` for the overshooting block, and the control block decodes to 32,768 `A`s.
