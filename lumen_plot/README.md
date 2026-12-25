# Lumen Plot (`lumen_plot`)

Comprehensive pure-Lumen mathematical graphing, scientific visualization, 2D/3D rendering, LaTeX-style math typesetting, statistical/engineering plotting, real-time streaming, animation, and multi-format export package with **zero external dependencies**.

Designed to run across the interpreter, bytecode VM, native LLVM, and ASM backends (16 source modules, all `<= 631` lines).

## Quick Start

```lumen
import math
import lumen_plot as lp

fn main():
    let fig = lp.figure_new(420, 280, lp.theme_light())
    lp.set_figure_title(fig, "Lumen Plot Demo: sin(x) & cos(x)")
    let ax = lp.add_subplot(fig, 1, 1, 1)
    lp.plot_func(ax, math.sin, -3.14, 3.14, 80, "sin(x)", nil, 2.0)
    lp.plot_func(ax, math.cos, -3.14, 3.14, 80, "cos(x)", nil, 2.0)
    lp.set_xlabel(ax, "x")
    lp.set_ylabel(ax, "y")

    let png = lp.to_png_bytes(fig)
    let svg = lp.render_figure_svg(fig)
    let html = lp.render_figure_html(fig, "Lumen Plot Demo")
    let roots = lp.find_roots(math.sin, 0.5, 6.0, 100)
    print("lumen_plot demo OK")
    print("  PNG bytes:  " + str(len(png)))
    print("  SVG bytes:  " + str(len(svg)))
    print("  HTML bytes: " + str(len(html)))
    print("  sin root:   " + str(roots[0]))
```

Run the bundled examples:

```powershell
lumen run examples\demo.lm
lumen run examples\scientific_suite.lm
lumen build --backend llvm examples\showcase_gallery.lm -o showcase.exe
```

`examples/showcase_gallery.lm` generates 5 visually inspected showcase figures:
1. **3D Surface (`z = sin(x) cos(y)`):** Z-buffered lit Viridis surface with mesh overlay, back walls/grid, and `z value` colorbar (`01_surface_3d.png`, `75,469 B`).
2. **3×3 Dark Scientific Dashboard:** PyQtGraph-style dark grid featuring array plots, multi-curve overlays, markers, Lissajous parametric grid, log-scale scatter, live yellow trace, filled area, region selection, and zoomed view (`02_dashboard_dark.png`, `133,840 B`).
3. **ODE Phase Portrait:** Unit limit cycle with vector-field quiver arrows, bidirectional RK4 streamlines, and bold origin axes (`03_phase_portrait.png`, `107,775 B`).
4. **3D FEM Beam Deformation:** Simply-supported sagging rectangular beam (`preserve_aspect`), discrete Turbo contour bands, undeformed wireframe overlay, bottom-left X/Y/Z orientation triad, and `u [mm]` colorbar (`04_beam_fem_3d.png`, `65,376 B`).
5. **Complex Domain Coloring (`f(z) = z²`):** `256×256` smooth phase wheel with white modulus contour rings, superscript math title, and `0..2π` colorbar (`05_complex_domain.png`, `272,152 B`).

## Architecture & Supported Features

| Module | Lines | Features |
| --- | --- | --- |
| `src/math_expr.lm` | 560 | Safe recursive-descent math expression parser & AST evaluator (depth/node guards, no `eval`), implicit multiplication (`2x`, `3sin(x)`, `(x+1)(x-1)`), LaTeX normalization (`\frac`, `\sqrt`, `\sin`, `\pi`), special functions (`sinc`, `erf`, `gamma`, `heaviside`, `piecewise`), complex arithmetic (`c_add/sub/mul/div/abs/arg/pow/exp/log/sqrt/sin/cos`). |
| `src/colormaps.lm` | 374 | `viridis`, `plasma`, `inferno`, `magma`, `cividis`, `turbo`, `jet`, `coolwarm`, `rdbu`, `hsv`, `twilight`, `hot`, `terrain`, `grayscale`; qualitative palettes (`tab10`, `okabe_ito`, `neon_dark`, `phase`); linear/log/symlog normalizers; discrete & custom colormaps; `theme_light`, `theme_dark`, `theme_publication`, `theme_desmos`. |
| `src/canvas.lm` | 598 | `lumen_image`-compatible RGBA buffer, clipping, AA lines (solid/dashed/dotted/dashdot), arrows, circles, scanline polygon fills, markers, Z-buffered 3D triangle & line rasterizer, and pure-Lumen PNG, BMP, APNG, and GIF89a (LZW) encoders. |
| `src/mathtext.lm` | 393 | Built-in 5×7 bitmap ASCII + Greek/math glyphs, LaTeX math AST parser (`\frac`, `^`, `_`, `\sqrt`, `\sum`, `\int`, Greek commands), UTF-8 safe `math_to_unicode`, raster math renderer (`math_draw_raster`), and SVG math text export. |
| `src/axes.lm` | 399 | Single/multi/nested subplot grids, inset axes, 2D & 3D coordinate frames, linear/log/symlog/inverted transforms, autoscale, Heckbert nice-number ticks, log ticks, and `general`/`sci`/`pi`/`pct` formatters. |
| `src/data_io.lm` | 242 | CSV & JSON series loaders, NaN/Inf cleaners, min-max & z-score normalization, moving average, linear & natural cubic spline interpolation, LTTB downsampling (`decimate_lttb`), and pluggable `backend_registry_new`/`register_backend`. |
| `src/calculus.lm` | 430 | Discontinuity-splitting function sampler, roots (bisection), extrema, numerical 1st/2nd derivatives, tangent lines, Simpson integration, Riemann boxes, Taylor polynomials, DFT spectrum, STFT spectrogram, Laplace evaluation, RK4 1D/2D/3D ODE solvers, bidirectional streamlines, logistic bifurcation, 1D Heat/Wave PDE steppers, grad/div/curl, complex domain coloring, Mandelbrot & Julia grids. |
| `src/stats.lm` | 325 | Normal/Exponential/Student-t/Chi-squared/Binomial/Poisson PDFs/CDFs/PMFs, mean/variance/stdev/quantiles/`box_stats`, covariance & correlation matrices, Gaussian-elimination polynomial regression (`polyfit`/`regression_fit` with R² & residuals), histogram binning, Silverman Gaussian KDE, and Q-Q normal points. |
| `src/plot2d.lm` | 525 | `plot_func`, `plot_expr`, `plot_parametric`, `plot_polar`, `plot_implicit` (marching squares), `plot_asymptote_v`, `plot_riemann`, `plot_tangent`, `plot_quiver`, `plot_streamlines`, `plot_phase_portrait`, `plot_complex_domain`, `plot_heatmap`, `plot_contour`, `plot_line`, `plot_scatter`, `plot_line_markers`, `plot_bubble`, `plot_bar`, `plot_barh`, `plot_area`, `plot_fill_between`, `plot_step`, `plot_stem`, `plot_errorbar`, `plot_hist`, `plot_kde`, `plot_box`, `plot_candlestick`, `plot_pie`/`donut`, `plot_radar`, `plot_region`, `plot_annotate`. |
| `src/plot3d.lm` | 313 | 3D camera (azimuth/elevation/distance, ortho/perspective, `set_aspect_3d`), `plot_surface`, `plot_parametric_surface`, `plot_wireframe`, `plot_line3d`, `plot_scatter3d`, `plot_mesh3d` (indexed quads + scalar field + discrete contours + reference wireframe overlay), and two-sided soft shading. |
| `src/engineering.lm` | 154 | Bode & Nyquist control-system plots, 3D simply-supported FEM beam deflection mesh (`beam_deflection_mesh`), shear force & bending moment diagrams, projectile trajectory, symplectic orbital integrator (`orbit_rk4`), and thermodynamic P-V curves. |
| `src/render_raster.lm` | 633 | Full 2D/3D software rasterizer with grid walls, Z-buffered lit triangles, wireframe edges, orientation triad gizmos, legends, colorbars, math-typeset labels, and PNG/BMP exporters. |
| `src/render_svg_export.lm` | 302 | Crisp SVG 1.1 vector export (with `<clipPath>` and painter-sorted 3D polygons), Encapsulated PostScript (EPS), LaTeX/TikZ (PGF), and minimal PDF 1.4 export. |
| `src/interactive_html.lm` | 168 | Self-contained zero-CDN HTML5 interactive viewer (pan/zoom/reset/cursor readout) and headless interaction controller (zoom, pan, undo/redo view stack, reset, synced axes, sliders, series toggles, box select, nearest point). |
| `src/realtime_anim.lm` | 153 | Ring-buffer streaming (`stream_new`/`stream_push`/`stream_stats`), easing functions, frame animation renderer, GIF89a/APNG/PNG-sequence exporters, and native LLVM `parallel_eval_grid` (2-arg `thread.spawn`). |
| `src/lib.lm` | 240 | Unified public API facade re-exporting all 15 submodules. |

## Performance (Native LLVM)

Measured on Windows with `lumen build --backend llvm` (`Lumen 0.90.0`), timed via `datetime.monotonic_ns()`:

| Operation | Time | Output |
| --- | --- | --- |
| 2D `sin(x)` `640×480` PNG | `214.07 ms` | `35,951 B` |
| 2D `sin(x)` `640×480` SVG | `2.57 ms` | `5,111 B` |
| 3D `28×28` Viridis surface PNG (`680×520`) | `445.56 ms` | `74,049 B` |
| Complex domain `f(z)=z²` PNG (`128×128` grid) | `564.40 ms` | `129,263 B` |
| Mandelbrot `200×160` (4 native OS threads) | `27.60 ms` | `200×160` grid |
| LTTB downsampling (`5,000 → 200` points) | `2.00 ms` | `200` points |
| `parallel_eval_grid` (4 OS threads) | Verified | Mandelbrot `128×96` + `sin·cos` `64×64` |

## Verification

```powershell
lumen pkg check .
lumen test --all-backends    # 3 test files passed across interp, vm, llvm, asm
lumen run examples\demo.lm
lumen run examples\scientific_suite.lm
```

## Not supported

Per Lumen's minimal-core design, the following belong in optional external/FFI ecosystem packages rather than pure-Lumen `lumen_plot`:

- **GPU & OS windowing backends:** OpenGL, Vulkan, Direct3D, Metal, WebGPU, native interactive window loops, mouse/touch OS event polling, and hardware-accelerated millions-of-points rendering. Plug external window/GPU renderers in via `backend_registry_new()` + `register_backend()`.
- **Full TeX/LaTeX compiler & vector math fonts:** Full `dvipng`/`pdflatex` engine, complex matrix/tensor/accent layout in raster mode, and OpenType math fonts. (SVG uses Unicode + standard math font fallbacks; `render_figure_pgf` emits TikZ source for external LaTeX compilation.)
- **Video codecs & heavy raster formats:** Direct MP4/WebM/WebP export (export GIF89a/APNG/PNG sequences and encode video externally with FFmpeg or companion packages).
- **Advanced 3D/CFD & CAS features:** Marching-cubes volume raymarching, surface-surface intersection meshes, full symbolic algebra/differentiation, and 3D vector-field SVG shading.
- **Interpreter/VM multithreading:** `parallel_eval_grid` uses `thread.spawn` and runs on native LLVM/ASM backends only.

## License

MIT — see [LICENSE](LICENSE).
