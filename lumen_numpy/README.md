# Lumen NumPy (`lumen_numpy`) v0.2.0

Comprehensive pure-Lumen **NumPy 2.x-compatible** N-D array library backed directly by Lumen stdlib `tensor.nd_*` — **zero external dependencies**, cross-verified directly against Python **`numpy 2.2.6`** (including two-way binary `.npy`/`.npz` file interoperability).

Works across `interp`, `vm`, `llvm`, and `asm` backends (14 source modules, all `<= 797` lines).

## Quick Start

```lumen
import lumen_numpy as np

fn main():
    let m = np.array([[0.0, -1.0, 0.0], [1.0, 0.0, 0.0], [2.0, 3.0, 4.0]])
    let ev = np.eigvals(m)                      # complex c128 eigenvalues: [±i, 4]
    let x7 = np.array([1.0, -2.0, 3.5, 0.0, 4.0, -1.5, 2.25])
    let sp = np.fft(x7, "ortho")                # Bluestein O(n log n) prime-length FFT -> c128
    let raw = np.npy_encode(sp)                 # exact NumPy .npy v1.0 <c16 binary format
    let back = np.npy_decode(raw)
    let r = np.roots(np.array([1.0, 0.0, 1.0])) # companion matrix -> [±i]
    print("eigvals: " + str(np.to_list(ev)))
    print("npy ok:  " + str(np.allclose(back, sp, 0.0, 0.0)))
    print("roots:   " + str(np.to_list(r)))
```

Run checks, tests & demo:

```powershell
lumen pkg check .
lumen test --all-backends
lumen run examples\demo.lm
```

## Supported Features (14 Modules)

| Module | Lines | Features |
| --- | --- | --- |
| `src/dtypes.lm` | 251 | 13 dtypes (`f64`, `f32`, `bf16`, `i64`, `i32`, `i16`, `i8`, `u32`, `u16`, `u8`, `bool`, `c128`, `c64`), `promote_types`, `result_type`, `finfo`, `iinfo`, `cast_scalar`, `strides_of`, `byte_strides`, `ravel_multi_index`, `unravel_index`. |
| `src/core.lm` | 702 | Native `tensor.nd_*`-backed `ndarray` (+ paired real/imag `c128`/`c64`), `array`/`asarray`/`from_flat`/`complex_array`, `zeros`/`empty`/`ones`/`full` (`*_like`), `real`/`imag`/`conj`, `reshape` (`-1`), `flatten`/`ravel`/`squeeze`/`expand_dims`, `transpose`/`T`/`swapaxes`/`moveaxis`, `get`/`set`, `slice_axis`, strided/reverse `slice_nd`, `broadcast_shape`/`broadcast_to`/`broadcast_arrays`, `astype`, `free`, `to_tensor`/`from_tensor`. |
| `src/creation.lm` | 271 | `arange`, `linspace`, `logspace`, `geomspace`, `eye`, `identity`, `diag`/`diagflat`, `tri`/`tril`/`triu`, `vander`, `meshgrid` (`xy`/`ij`), `indices`, `fromfunction`, `atleast_1d/2d/3d`, and complex scalar math helpers. |
| `src/shape_ops.lm` | 797 | `mask_select`, `compress`, `extract`, `take`, `put`, `nonzero`/`flatnonzero`/`count_nonzero`/`argwhere`, `concatenate`, `stack`/`vstack`/`hstack`/`dstack`/`column_stack`, `split`/`array_split`/`hsplit`/`vsplit`, `tile`/`repeat`/`append`/`insert`/`delete`/`trim_zeros`, `pad` (`constant`/`edge`/`reflect`/`symmetric`/`wrap`), `where`, `clip`, `flip`/`fliplr`/`flipud`/`rot90`/`roll`, `isclose`/`allclose`/`array_equal`, axis-aware `sort`/`argsort`, `partition`/`argpartition`, `unique_full`/`unique`, `searchsorted` (`left`/`right`), set ops (`isin`/`union1d`/`intersect1d`/`setdiff1d`/`setxor1d`), `format_array`. |
| `src/ops.lm` | 576 | Broadcasted native `tensor.nd_*` + complex `c128` arithmetic (`add`/`sub`/`mul`/`div`/`true_divide`/`floor_div`/`mod_arr`/`fmod`/`pow`), `maximum`/`minimum`/`fmax`/`fmin`/`hypot`/`arctan2`/`copysign`/`logaddexp`/`logaddexp2`/`heaviside`, full real & complex unary ufuncs (`exp`/`log`/`sqrt`/`sin`/`cos`/`tan`/`sinh`/`cosh`/`tanh`/`arcsin`/`arccos`/`arctan`/`arcsinh`/`arccosh`/`arctanh`/`sinc`/`erf`/`erfc`/`gamma`/`lgamma`/`relu`/`sigmoid`/`softmax`/`angle`/`unwrap`/`round_decimals`), `bool` comparisons & logic, `isnan`/`isinf`/`isfinite`/`signbit`/`nan_to_num`, bitwise ops (`and`/`or`/`xor`/`not`/`left_shift`/`right_shift`/`packbits`/`unpackbits`). |
| `src/stats_signal.lm` | 593 | Axis-aware reductions (`keepdims`) + full `nan*` suite (`nansum`, `nanprod`, `nanmean`, `nanvar`, `nanstd`, `nanmin`, `nanmax`, `nanargmin`, `nanargmax`, `nanmedian`, `nanquantile`, `nanpercentile`, `nancumsum`, `nancumprod`), `average` (weighted), `quantile`/`percentile` (`linear`/`lower`/`higher`/`midpoint`/`nearest`), `diff`/`ediff1d`, `gradient_1d`, `trapezoid`/`trapz` (optional `x`), `convolve_1d`/`correlate_1d`, `bincount`, `digitize`, `histogram` (`density`), `histogram2d`, `interp`, `cov`, `corrcoef`. |
| `src/linalg.lm` | 515 | Zero-copy native `matmul` (+ complex `c128`), `multi_dot`, `dot`, `vdot` (conjugating), `inner`, `outer`, `kron`, `cross`, `trace`, `norm_basic`, `lu`, `det`, `slogdet`, `cholesky` (`upper`), `solve`, `inv`, Householder `qr` (`reduced`/`complete`), symmetric Jacobi `eigh`/`eigvalsh`. |
| `src/linalg_decomp.lm` | 481 | General real `eig`/`eigvals` (Hessenberg + shifted QR + complex inverse iteration → `c128`), one-sided Jacobi `svd` (`full_matrices`) & `svdvals`, `pinv`, `lstsq`, `matrix_rank`, `cond`, `matrix_power`, scaling-and-squaring `matrix_exp`, `tensorsolve`, `tensorinv`, and full `norm` (`fro`/`nuc`/`1`/`-1`/`2`/`-2`/`inf`/`-inf`). |
| `src/fft.lm` | 367 | Iterative Cooley-Tukey radix-2 + **Bluestein Chirp-Z $O(n \log n)$** arbitrary-length FFT returning true `c128` arrays: `fft`, `ifft`, `rfft`, `irfft`, `hfft`, `ihfft`, `fft2`, `ifft2`, `rfft2`, `irfft2`, `fftfreq`, `rfftfreq`, N-D `fftshift`/`ifftshift`, `norm` modes (`backward`/`ortho`/`forward`), windows (`hanning`, `hamming`, `blackman`, `bartlett`, `kaiser`). |
| `src/random.lm` | 372 | Deterministic seedable RNG (`rng_new`): `uniform`, `rand`, `normal`/`randn`, `lognormal`, `randint`, `exponential`, `gamma`, `beta`, `chisquare`, `f_dist`, `standard_t`, `laplace`, `logistic`, `gumbel`, `rayleigh`, `weibull`, `pareto`, `cauchy`, `triangular`, `binomial`, `geometric`, `negative_binomial`, `poisson` (Knuth + PTRS for large $\lambda$), `dirichlet`, `multivariate_normal` (Cholesky), `permutation`, `shuffle`, `choice`. |
| `src/polynomial.lm` | 265 | `polyval`, `polyfit`, `polyadd`/`polysub`/`polymul`/`polydiv`, `polyder`, `polyint`, companion-matrix `roots` (`c128`), Chebyshev (`chebval`, `chebfit`), Legendre (`legval`, `legfit`), Hermite (`hermval`), Laguerre (`lagval`). |
| `src/einsum.lm` | 223 | Explicit, implicit, broadcasting, complex `c128`, and **ellipsis (`...`)** `einsum`, plus `tensordot`. |
| `src/io.lm` | 386 | Spec-compliant `.npy` v1.0/v2.0 binary reader/writer (12 binary dtypes, `<` & `>` endianness, Fortran-order transpose on load), `.npz` ZIP archive reader/writer (`compress.zip_pack`/`zip_unpack_max`), `savetxt`/`loadtxt`. |
| `src/lib.lm` | 402 | Unified public API facade re-exporting all 13 submodules. |

## Verification & Cross-Check vs Real NumPy 2.2.6

- **Expected values:** Generated directly from Python `3.11.0` + **`numpy 2.2.6`** (`eigvals`, `slogdet`, `svdvals`, `norm("nuc"/"2"/"-1")`, prime-length `fft7` ortho, `kaiser`, `chebval`, `legval`, `hermval`, `lagval`, `roots`, `logaddexp`, `pad` reflect/symmetric, `packbits`).
- **Two-way binary `.npy`/`.npz` interop:** Verified reading 9/9 files saved by `numpy 2.2.6` (`<f8`, `>f8`, Fortran-order, `c128`, `i32`, `u8`, `bool`, stored `.npz`, compressed `.npz`) **and** reading back `lumen_numpy`-saved `.npy`/`.npz` files in Python `numpy 2.2.6` with `np.array_equal`.
- **All-backend suite:** `lumen test --all-backends` → **`2 file(s) passed; 0 failed (55.48s)`** across `interp`, `vm`, `llvm`, and `asm`.

## Performance (Native LLVM vs NumPy 2.2.6)

Measured on Windows (`Lumen 0.90.0` `lumen build --backend llvm` vs Python `numpy 2.2.6` best-20-avg):

| Operation | `lumen_numpy` v0.2.0 | NumPy 2.2.6 (C/BLAS) | Ratio |
| --- | --- | --- | --- |
| `matmul 64×64` (`f64`, zero-copy) | **`0.1057 ms`** | `0.0490 ms` | `2.2×` |
| `add 100k f64` (`tensor.nd_add`) | **`1.8799 ms`** | `0.3179 ms` | `5.9×` |
| `fft 1024` radix-2 (`c128`) | **`2.4279 ms`** | `0.3815 ms` | `6.4×` |
| `fft 257` prime Bluestein (`c128`) | **`5.0607 ms`** | `0.0582 ms` | `87×` |
| `svdvals 24×16` Jacobi | **`4.0860 ms`** | `0.0342 ms` | `119×` |
| `eigvals 16×16` Hessenberg-QR | **`28.3782 ms`** | `0.1092 ms` | `260×` |
| `matrix_exp 8×8` | **`2.8462 ms`** | — | — |

## Not supported

- **Operator overloading (`a + b`, `a @ b`, `a[i, j]` syntax):** Lumen uses explicit function calls (`np.add`, `np.matmul`, `np.get`, `np.slice_nd`).
- **Exotic NumPy dtypes:** `float16`, `float128`, `int128`, structured record dtypes, `datetime64`/`timedelta64`, object/string arrays, and masked arrays (`np.ma`). (`bf16` is supported in memory via `tensor.nd_*` and should be cast to `f32`/`f64` before `.npy` export.)
- **Complex/batched `eig`/`svd`/`solve` & general Schur decomposition:** `eig`/`eigvals`/`svd`/`cholesky`/`lu`/`qr`/`solve` operate on 2D real matrices (`eig` returns `c128` outputs; `matmul`/`dot`/`vdot`/`outer`/`einsum`/`fft` fully support `c128`).
- **True non-copying strided views & C-contiguous memory buffers for `bool`/`u8`/`i8`/`u16`/`i16`/`u32`:** `bool` and narrow integer dtypes use flat list storage when not native to `tensor.nd_*`.
- **Full `np.savez_compressed` deflate ratio control, `mmap_mode`, `einsum_path` optimizer, and `np.random` PCG64 bit-stream parity with CPython.**

## License

MIT — see [LICENSE](LICENSE).
