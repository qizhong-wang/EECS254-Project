# Kernel sources

Paths below are relative to the reference repository root (`WAFERMAP_REPO`).
Files are byte-for-byte snapshots of its working tree, including existing local edits;
they are not asserted to be pristine upstream releases. All entry points in each
file are listed, including entry points not launched by the benchmark host.
No host code or precompiled binaries are included.

## Provenance and entry points

| Benchmark | Local file | Original path | Origin suite | Kernel function:original line |
| --- | --- | --- | --- | --- |
| mt | [mt/MatrixTranspose_Kernels.cl](mt/MatrixTranspose_Kernels.cl) | `mgpusim/benchmarks/amdappsdk/matrixtranspose/native/MatrixTranspose_Kernels.cl` | AMD APP SDK | `matrixTranspose:27` |
| nw | [nw/nw.cl](nw/nw.cl) | `mgpusim/benchmarks/rodinia/nw/native/nw.cl` | Rodinia | `nw_kernel1:18, nw_kernel2:102` |
| relu | [relu/kernels.cl](relu/kernels.cl) | `mgpusim/benchmarks/dnn/layer_benchmarks/relu/kernels.cl` | MGPUSim DNN | `ReLUForward:2` |
| aes | [aes/kernels.cl](aes/kernels.cl) | `mgpusim/benchmarks/heteromark/aes/kernels.cl` | Hetero-Mark | `Encrypt:95` |
| scnv | [scnv/SimpleConvolution_Kernels.cl](scnv/SimpleConvolution_Kernels.cl) | `mgpusim/benchmarks/amdappsdk/simpleconvolution/SimpleConvolution_Kernels.cl` | AMD APP SDK | `simpleNonSeparableConvolution:38, simpleSeparableConvolutionPass1:103, simpleSeparableConvolutionPass2:144` |
| fft | [fft/fft.cl](fft/fft.cl) | `mgpusim/benchmarks/shoc/fft/fft.cl` | SHOC | `fft1D_512:176, ifft1D_512:207, chk1D_512:246` |
| fir | [fir/kernels.cl](fir/kernels.cl) | `mgpusim/benchmarks/heteromark/fir/kernels.cl` | Hetero-Mark | `FIR:33` |
| gemm | [gemm/gemm.cl](gemm/gemm.cl) | `mgpusim/benchmarks/polybench/gemm/native/gemm.cl` | PolyBench/GPU | `gemm:17` |
| 2mm | [2mm/2mm.cl](2mm/2mm.cl) | `mgpusim/benchmarks/polybench/mm2/native/2mm.cl` | PolyBench/GPU | `mm2_kernel1:18, mm2_kernel2:43` |
| 3mm | [3mm/3mm.cl](3mm/3mm.cl) | `mgpusim/benchmarks/polybench/mm3/native/3mm.cl` | PolyBench/GPU | `mm3_kernel1:18, mm3_kernel2:40, mm3_kernel3:62` |
| syrk | [syrk/syrk.cl](syrk/syrk.cl) | `mgpusim/benchmarks/polybench/syrk/native/syrk.cl` | PolyBench/GPU | `syrk_kernel:19` |
| syr2k | [syr2k/syr2k.cl](syr2k/syr2k.cl) | `mgpusim/benchmarks/polybench/syr2k/native/syr2k.cl` | PolyBench/GPU | `syr2k_kernel:18` |
| lud | [lud/lud.cl](lud/lud.cl) | `mgpusim/benchmarks/rodinia/lud/native/lud.cl` | Rodinia (reference repository suite) | `lud_kernel1:3, lud_kernel2:13` |
| gauss | [gauss/gaussian.cl](gauss/gaussian.cl) | `mgpusim/benchmarks/rodinia/gaussian/native/gaussian.cl` | Rodinia | `Fan1:19, Fan2:32` |
| bfs | [bfs/kernels.cl](bfs/kernels.cl) | `mgpusim/benchmarks/shoc/bfs/native/kernels.cl` | SHOC | `BFS_kernel_warp:34` |

| gemm | [gemm/gemmj/gemm.cl](gemm/gemmj/gemm.cl) | `mgpusim/benchmarks/polybench/gemmj/native/gemm.cl` | PolyBench/GPU, reference j-major variant | `gemm_j:21` |
| lud | [lud/ludblocked.cl](lud/ludblocked.cl) | `mgpusim/benchmarks/rodinia/ludblocked/native/ludblocked.cl` | Rodinia, reference blocked variant | `ludblocked_diagonal:11, ludblocked_perimeter:44, ludblocked_internal:108` |
| lud | [lud/ludgpgpu_cyclic2d.cl](lud/ludgpgpu_cyclic2d.cl) | `mgpusim/benchmarks/rodinia/ludblocked/native/ludgpgpu_cyclic2d.cl` | Rodinia/GPGPU-style reference variant | `ludgpgpu_diagonal:11, ludgpgpu_perimeter:41, ludgpgpu_internal:87` |

## License and version notes

- `mt` and `scnv`: AMD copyright and redistribution conditions are retained in each `.cl` header (original lines 1–15).
- `fir`: Northeastern University/NUCAR permission, redistribution, non-endorsement, and disclaimer text is retained in `heteromark/fir/kernels.cl:1–31`.
- The remaining files contain no standalone license grant. The reference distribution has an MIT license at `mgpusim/LICENSE:1–21` (Project Akita Authors, 2017); this repository-level notice alone does not establish the separate upstream licensing of every third-party benchmark. Upstream-specific license provenance remains unverified. Existing file comments and attribution are preserved.
- `gemm`, `2mm`, `3mm`, `syrk`, and `syr2k` are reference-modified PolyBench/GPU variants, as described in their headers (original lines 1–8). `lud` is the unblocked two-kernel implementation under `rodinia/lud`, not `ludblocked`.
- The additional `gemm/gemmj/gemm.cl` and blocked LUD files preserve the variants used by experiment launchers. `ludgpgpu_cyclic2d.cl:5–9` selects row-major storage with `LUD_ROW_MAJOR`; without it the file uses tile-major storage. No binaries were copied or matched to these sources.
- `gauss` preserves the reference working-tree source including optional `TILE2D_LAYOUT`/`TILE2D_COLPAGE` branches (`gaussian.cl:3–17`).
- AMD source headers contain non-UTF-8 bytes and NW uses CRLF; these bytes were retained.

## SHA-256 inventory

Paths in this table are relative to `inputs/kernels/`.

| File | SHA-256 |
| --- | --- |
| `mt/MatrixTranspose_Kernels.cl` | `a89769e61e543ab47dbd2d78c7cd0a800423f81a13d02c7dac128136db99b86f` |
| `nw/nw.cl` | `83d56edec9ac51e8be5bc529befc2b237bf8ddfa23c7199b1c421fd12d7f02c8` |
| `relu/kernels.cl` | `a1f93985b4c9b4e899d9b0b6751b48d5224b7bb5492fbca379ccd7dd1e17f0af` |
| `aes/kernels.cl` | `f233c4f2b95a12f0f2943a31e70a09c605483877afc653ffd493a7777926ed7d` |
| `scnv/SimpleConvolution_Kernels.cl` | `58186ed9f278849fe1f4d07ef5e927172c37e4e885c368c0be5ce6a56f5ae116` |
| `fft/fft.cl` | `f31b70652314ac03b50276bf1231e3f4ef86d0e472885697f3a1fd7ad3b9f39b` |
| `fir/kernels.cl` | `5de53f4728d065263ab40c769f5cb49e6bbe6b601fa5dd7bbd943e7e5402d8c4` |
| `gemm/gemm.cl` | `7b4e2ce8040881cf9147b1d21061c6a23f19d20e440154aa5fdc5282d711192f` |
| `2mm/2mm.cl` | `065c7e688dbf39e54cf2fd379a69722bdecc38a34e18054f11d6902e0bc4abc4` |
| `3mm/3mm.cl` | `080d4dfa82e2426de7a7e96f1280590e869d74be99d822d6dbd7256dc7ebc223` |
| `syrk/syrk.cl` | `d4bc8b3aab7456bbbf707d39786028a502f1dc1d11af5c59636e357ca3b175ed` |
| `syr2k/syr2k.cl` | `a698171162436f715420ef0bab9345afa57a4d5ea07c055b162b1873aa80c705` |
| `lud/lud.cl` | `802cabdafc2dc5682f87be441a29fe9b678a9ca5dab283ce6a273da2c4edee18` |
| `gauss/gaussian.cl` | `0af52e525b351787d03d7ed6e76da80169de3b8eb70292a68fe611c21f4d01e5` |
| `bfs/kernels.cl` | `43d534ee8fbd957ef6d819b6ef2e7f9f33ce14822ed20562669c32acb6d14b18` |
| `gemm/gemmj/gemm.cl` | `0d079eb0b0abbb918ca71d20e14f81c1b29a9c342efea486c95c4114a00f9395` |
| `lud/ludblocked.cl` | `a2fed3e04ffb2a1bf5c3aa1cb8ee9d27774d5d4ab38b09226e1b44ecac491fcb` |
| `lud/ludgpgpu_cyclic2d.cl` | `a71913bb2b1c21da951612390c82524dbf108a7c26ce2ed5d1d3bd473954c4c3` |
