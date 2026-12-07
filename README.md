# EECS254 Project

Compiler-based static workload classification for GPU placement.

## M0: kernel corpus

The repository contains 18 OpenCL source files for 15 benchmarks:
mt, nw, relu, aes, scnv, fft, fir, gemm, 2mm, 3mm, syrk, syr2k, lud, gauss, and bfs.
[SOURCES.md](inputs/kernels/SOURCES.md) lists each original path, origin suite,
kernel entry point and source line, license observations, and SHA-256 checksum.

GEMM includes both ordinary and j-major variants. LUD includes the unblocked,
blocked, and GPGPU-style blocked sources. These are distinct implementations;
select the source and compile-time options matching the intended experiment.
Files retain their original bytes, including comments, line endings, and header
encoding. Some files are modified benchmark variants from the reference checkout.

The LLVM plugin, build system, and lit tests are not implemented in M0.
No classification results are available yet. M0 imported sources and documented
placement/launch behavior without executing kernels or simulations.

## Verify the imported files

From this repository root, run the following with Python 3. It checks all 18
files, their SHA-256 hashes, and coverage of all 15 benchmarks. It needs no
reference repository, compiler, GPU, or network access.

```sh
python3 - <<'PY'
from pathlib import Path
import hashlib
import re

root = Path('inputs/kernels')
entries = re.findall(r'^\| `([^`]+\.cl)` \| `([0-9a-f]{64})` \|$',
                     (root / 'SOURCES.md').read_text(), re.MULTILINE)
expected = set('mt nw relu aes scnv fft fir gemm 2mm 3mm syrk syr2k lud gauss bfs'.split())
assert len(entries) == 18
assert len({name for name, _ in entries}) == 18
assert {Path(name).parts[0] for name, _ in entries} == expected
assert {str(p.relative_to(root)) for p in root.rglob('*.cl')} == {name for name, _ in entries}
for name, digest in entries:
    assert hashlib.sha256((root / name).read_bytes()).hexdigest() == digest, name
print('PASS: 18 files, 15 benchmarks, all SHA-256 hashes match')
PY
```

To audit provenance, compare an imported file with the corresponding original
path listed in SOURCES.md using `cmp`. That optional audit needs access to the
reference checkout at the imported revision; the verification above is entirely
self-contained. M0 does not establish binary/source equivalence for any existing
precompiled simulator kernels.

## M1 status: infrastructure work pending

`inputs/kernels/entrypoints.json` records 22 launched kernel entry points for
15 benchmarks, with source-load and launch citations relative to
`WAFERMAP_REPO`. It selects GEMM-j and GPGPU-style blocked LUD for the main
6-GPM configuration. This is driver metadata; future compiler analyses must
receive selected IR functions without benchmark-specific logic.

Toolchain preflight on 2026-12-06 found no `clang`, `clang-18`, `llvm-config`,
`llvm-config-18`, `opt-18`, `FileCheck-18`, or `cmake` on PATH. No LLVM
`ScalarEvolution.h` or `LLVMConfig.cmake` was found in the searched system and
user installation locations. Consequently there are no installed LLVM tool,
include, or CMake package paths to record yet. Available tools include
`/usr/bin/ninja`, `/usr/bin/g++`, and `/usr/bin/python3`.
The checked host is aarch64 / CentOS Stream 9; `/home` had about 780 MB free.
No toolchain was downloaded or installed. Work is being transferred to another
server at the user's request; repeat the preflight there before choosing paths.

M1 is **not complete**: CMake/plugin/lit infrastructure, the IR driver,
`wm-list-mem`, synthetic tests, and real-kernel analysis results remain to be
implemented and validated. No compile, analysis, or runtime result is claimed.
The eventual build and tests must be self-contained and must not require the
reference checkout. Reports remain private and are not included in Git.
