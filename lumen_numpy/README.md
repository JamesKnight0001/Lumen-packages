# Lumen NumPy (`lumen_numpy`)

Pure-Lumen NumPy-compatible N-D array library backed directly by Lumen stdlib `tensor.nd_*` contiguous storage and broadcasted kernels — **zero external dependencies**.

Works across `interp`, `vm`, `llvm`, and `asm` backends.

## Quick Start

```lumen
import lumen_numpy as np

fn main():
    let a = np.array([[4.0, 1.0, 2.0], [1.0, 3.0, 0.0], [2.0, 0.0, 5.0]])
    let b = np.array([9.0, 7.0, 17.0])
    let x = np.solve(a, b)
    let eig = np.eigh(a)
    let c = np.einsum("ij,jk->ik", [a, np.inv(a)])
    print("solve x: " + str(np.to_list(x)))
    print("eigvals: " + str(np.to_list(eig["values"])))
    print("A * inv(A) == I: " + str(np.allclose(c, np.eye(3), 1.0e-7, 1.0e-7)))
```

Run tests & demo:

```powershell
lumen pkg check .
lumen test --all-backends
lumen run examples\demo.lm
```

## Supported Features

| Module | Features |
| --- | --- |
| `src/core.lm` | `array`, `from_flat`, `zeros`/`ones`/`full` (`*_like`), `arange`, `linspace`, `logspace`, `geomspace`, `eye`, `identity`, `diag`, `tri`/`tril`/`triu`, `meshgrid`, `reshape` (with `-1` inference), `flatten`, `ravel`, `squeeze`, `expand_dims`, `transpose`/`T`, `swapaxes`, `get`/`set` (negative indices), `slice_axis`, `broadcast_shape`/`broadcast_to`, `astype`, `free`, `to_tensor`/`from_tensor`. |
| `src/shape_ops.lm` | `mask_select`, `take`, `nonzero`, `concatenate`, `stack`, `vstack`, `hstack`, `split`, `where`, `clip`, `flip`, `roll`, `isclose`/`allclose`/`array_equal`, `sort`, `argsort`, `unique`, `searchsorted`, `format_array`. |
| `src/ops.lm` | Broadcasted native `tensor.nd_*` arithmetic (`add`/`sub`/`mul`/`div`/`exp`/`log`/`relu`/`softmax`), scalars, `pow`, `mod_arr`, `maximum`/`minimum`, trig/hyperbolic/rounding/error ufuncs, comparisons & logical ops, `isnan`/`isinf`/`isfinite`/`nan_to_num`, axis-aware reductions (`sum`, `nansum`, `prod`, `mean`, `nanmean`, `variance`, `std`, `min`, `max`, `ptp`, `argmin`, `argmax`, `keepdims`), `any`/`all`, `quantile`/`percentile`/`median`, `cumsum`/`cumprod`, `diff`, `gradient_1d`, `trapz`, `convolve_1d`/`correlate_1d` (`full`/`same`/`valid`), `bincount`, `histogram`, `cov`, `corrcoef`, `polyval`. |
| `src/linalg.lm` | Native `matmul` (incl. batched N-D), `dot`, `vdot`, `outer`, `kron`, `cross`, `trace`, `norm` (`fro`/`1`/`2`/`inf`), `lu` (PLU), `det`, `cholesky`, `solve` (1D & 2D RHS), `inv`, Householder `qr`, symmetric Jacobi `eigh`, `svd`, `pinv`, `lstsq`, `matrix_rank`, `cond`, `matrix_power`. |
| `src/fft.lm` | Iterative Cooley-Tukey radix-2 `fft`/`ifft` (with exact DFT fallback for arbitrary lengths), `rfft`/`irfft`, `fft2`, `fftfreq`, `fftshift`/`ifftshift`, `hanning`, `hamming`, `blackman`. |
| `src/random.lm` | Deterministic seedable RNG (`rng_new`, independent of global `rand`): `uniform`, `rand`, `normal`/`randn` (Box-Muller), `randint`, `exponential`, `gamma` (Marsaglia-Tsang), `beta`, `chisquare`, `binomial`, `poisson`, `permutation`, `shuffle`, `choice`. |
| `src/einsum.lm` | Explicit (`"ij,jk->ik"`, `"ij->ji"`, `"ii->i"`, `"ij->"`, `"i,j->ij"`, `"bij,bjk->bik"`) and implicit (`"ij,jk"`) Einstein summation with strict validation and safety limits. |

## Performance (Native LLVM)

Measured on Windows with `lumen build --backend llvm` (`Lumen 0.90.0`), timed via `datetime.monotonic_ns()`:

| Operation | Time | Output |
| --- | --- | --- |
| `matmul` `64×64` (`f64`, native `tensor.nd_matmul`) | `0.2954 ms` | `sum=-1054.5996414512324` |
| `solve` `64×64` SPD linear system | `0.8261 ms` | `x0=-0.26544908187358573` |
| `fft` `1024`-pt radix-2 | `1.3766 ms` | `dc=-29.58398920213788` |
| `add` `100,000` `f64` elements (native `tensor.nd_add`) | `1.1109 ms` | `len=100000` |

`lumen test --all-backends`: `1 file(s) passed; 0 failed (45.55s)` across `interp, vm, llvm, asm`.

## Not supported

- **Operator overloading (`a + b`, `a @ b`):** Lumen uses explicit function calls (`np.add(a, b)`, `np.matmul(a, b)`).
- **Complex/bool/u8 native dtypes in `tensor.nd_*`:** Backing storage uses stdlib dtypes (`f64`, `f32`, `i64`, `i32`, `bf16`); FFT represents complex spectra as `{"re": ..., "im": ...}` arrays, and boolean masks use `i32` (`0`/`1`).
- **Non-symmetric general `eig`:** `eigh` handles real symmetric matrices; general complex Schur eigendecomposition is not yet included.
- **Large prime-length FFT (`Bluestein`):** Arbitrary non-power-of-2 lengths use exact $O(n^2)$ DFT.
- **SciPy/Pandas layers:** Optimization, ODE/PDE, sparse matrices, DataFrames, and ML belong in companion packages (`lumen_science`, `lumen_dataframe`, `lumen_ml`).

## License

MIT — see [LICENSE](LICENSE).
