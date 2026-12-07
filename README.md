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
