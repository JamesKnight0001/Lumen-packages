# Lumen Plot (`lumen_plot`)

Comprehensive pure-Lumen mathematical graphing, scientific visualization, 2D/3D rendering, LaTeX-style math typesetting, statistical/engineering plotting, real-time streaming, animation, and multi-format export package with **zero external dependencies**.

Designed to run across the interpreter, bytecode VM, native LLVM, and ASM backends (18 source modules, all `<= 691` lines).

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

`examples/showcase_gallery.lm` generates 8 visually inspected publication-grade showcase figures:
1. **3D Surface (`z = sin(x) cos(y)`):** Smooth Gouraud + Blinn-Phong Viridis surface with AA mesh overlay, 3D numeric axis ticks, back-wall grids, and rotated `z value` colorbar (`01_surface_3d.png`, `303,909 B`).
2. **3×3 Dark Studio Scientific Dashboard:** Obsidian slate `#0d1117`/`#131823` theme with glowing multi-layer traces, rounded cards, `[A]` badges, Lissajous parametric grid, log-scale scatter, live yellow trace, gradient filled area, region selection, and zoomed view (`02_dashboard_dark.png`, `226,749 B`).
3. **ODE Phase Portrait:** Unit limit cycle with vector-field arrows, bidirectional RK4 streamlines with directional arrowheads, hollow equilibrium marker, and arrowed origin axes (`03_phase_portrait.png`, `134,492 B`).
4. **3D FEM Beam Deformation:** Simply-supported beam (`set_aspect_3d(true)`), discrete Turbo contour bands, undeformed wireframe, green pin/roller support pads underneath, rounded X/Y/Z orientation triad card, and `u [mm]` colorbar (`04_beam_fem_3d.png`, `92,255 B`).
5. **Complex Domain Coloring (`f(z) = z²`):** Unit-circle bilinear phase interpolation with smooth white modulus contour rings, superscript math title, and `0..2π` colorbar (`05_complex_domain.png`, `564,140 B`).
6. **Scientific Suite (2×2):** Bode magnitude/phase plots, rounded histogram + Silverman KDE, and smooth escape-time Inferno Mandelbrot set with auto-spaced colorbar (`06_scientific_suite.png`, `154,180 B`).
7. **Calculus Plot:** `sin(x)` with translucent midpoint Riemann sum rectangles, dashed tangent line at `x = 1`, arrowed origin axes, and bisection roots (`07_calculus_riemann.png`, `60,368 B`).
8. **Statistical Analysis (2×2):** OLS regression + 95% confidence band, rounded grouped box plots, discrete annotated correlation matrix, and Okabe-Ito donut chart (`08_stats_showcase.png`, `77,091 B`).

## Architecture & Supported Features

| Module | Lines | Features |
| --- | --- | --- |
| `src/math_expr.lm` | 560 | Safe recursive-descent math expression parser & AST evaluator (depth/node guards, no `eval`), implicit multiplication (`2x`, `3sin(x)`, `(x+1)(x-1)`), LaTeX normalization (`\frac`, `\sqrt`, `\sin`, `\pi`), special functions (`sinc`, `erf`, `gamma`, `heaviside`, `piecewise`), complex arithmetic (`c_add/sub/mul/div/abs/arg/pow/exp/log/sqrt/sin/cos`). |
| `src/colormaps.lm` | 374 | `viridis`, `plasma`, `inferno`, `magma`, `cividis`, `turbo`, `jet`, `coolwarm`, `rdbu`, `hsv`, `twilight`, `hot`, `terrain`, `grayscale`; qualitative palettes (`tab10`, `okabe_ito`, `neon_dark`, `phase`); linear/log/symlog normalizers; discrete & custom colormaps; `theme_light`, `theme_dark`, `theme_publication`, `theme_desmos`. |
| `src/canvas.lm` | 691 | `lumen_image`-compatible RGBA buffer, clipping, SDF capsule AA lines (solid/dashed/dotted/dashdot), rounded rectangles, soft drop shadows, vertical gradient polygon fills, notched dart arrows, markers, Gouraud Z-buffered 3D triangles & AA 3D lines, and pure-Lumen PNG, BMP, APNG, GIF89a (LZW) encoders. |
| `src/vector_font.lm` | 430 | Proportional geometric sans-serif SDF vector font (all printable ASCII 32..126 including `&`, `$`, `{}`, plus 22 Greek/math symbols), bold/regular weight, italic shear, proportional kerning, and arbitrary rotation (`-90°` vertical Y-axis labels). |
| `src/mathtext.lm` | 301 | LaTeX math AST parser (`\frac`, `^`, `_`, `\sqrt`, `\sum`, `\int`, Greek commands), UTF-8 safe `math_to_unicode`, proportional vector math renderer, and SVG math text export. |
| `src/axes.lm` | 414 | Single/multi/nested subplot grids, inset axes, figure subtitles, auto colorbar right-margin reservation, 2D & 3D frames, linear/log/symlog/inverted transforms, autoscale, Heckbert nice-number ticks, log ticks, and `general`/`sci`/`pi`/`pct` formatters. |
| `src/data_io.lm` | 242 | CSV & JSON series loaders, NaN/Inf cleaners, min-max & z-score normalization, moving average, linear & natural cubic spline interpolation, LTTB downsampling (`decimate_lttb`), and pluggable `backend_registry_new`/`register_backend`. |
| `src/calculus.lm` | 436 | Discontinuity-splitting function sampler, roots (bisection), extrema, numerical 1st/2nd derivatives, tangent lines, Simpson integration, Riemann boxes, Taylor polynomials, DFT spectrum, STFT spectrogram, Laplace evaluation, RK4 1D/2D/3D ODE solvers, bidirectional streamlines, logistic bifurcation, 1D Heat/Wave PDE steppers, grad/div/curl, complex domain coloring, Mandelbrot & Julia grids. |
| `src/stats.lm` | 325 | Normal/Exponential/Student-t/Chi-squared/Binomial/Poisson PDFs/CDFs/PMFs, mean/variance/stdev/quantiles/`box_stats`, covariance & correlation matrices, Gaussian-elimination polynomial regression (`polyfit`/`regression_fit` with R² & residuals), histogram binning, Silverman Gaussian KDE, and Q-Q normal points. |
| `src/plot2d.lm` | 527 | `plot_func`, `plot_expr`, `plot_parametric`, `plot_polar`, `plot_implicit` (marching squares), `plot_asymptote_v`, `plot_riemann`, `plot_tangent`, `plot_quiver`, `plot_streamlines`, `plot_phase_portrait`, `plot_complex_domain`, `plot_heatmap`, `plot_contour`, `plot_line`, `plot_scatter`, `plot_line_markers`, `plot_bubble`, `plot_bar`, `plot_barh`, `plot_area`, `plot_fill_between`, `plot_step`, `plot_stem`, `plot_errorbar`, `plot_hist`, `plot_kde`, `plot_box`, `plot_candlestick`, `plot_pie`/`donut`, `plot_radar`, `plot_region`, `plot_annotate`. |
| `src/plot3d.lm` | 341 | 3D camera (azimuth/elevation/distance, ortho/perspective, `set_aspect_3d`), `plot_surface`, `plot_parametric_surface`, `plot_wireframe`, `plot_line3d`, `plot_scatter3d`, `plot_mesh3d` (indexed quads + scalar field + discrete contours + reference wireframe overlay), and two-sided soft shading. |
| `src/engineering.lm` | 168 | Bode & Nyquist control-system plots, 3D simply-supported FEM beam deflection mesh (`beam_deflection_mesh`), shear force & bending moment diagrams, projectile trajectory, symplectic orbital integrator (`orbit_rk4`), and thermodynamic P-V curves. |
| `src/render_3d.lm` | 231 | Dedicated 3D software rasterizer: back walls & grids, 3D numeric axis ticks, Gouraud + Blinn-Phong lit surfaces, depth-tested AA wireframe edges, discrete/continuous FEM meshes with green support pads, 3D lines/scatter, and shadowed X/Y/Z orientation triad card. |
| `src/render_raster.lm` | 581 | Publication-grade 2D rasterizer: subtle minor grids, outward ticks, `-90°` rotated Y-axis labels, gradient fills, unit-circle bilinear complex domain coloring, discrete annotated heatmaps / bilinear fractals, streamline arrowheads, dark glow traces, rounded shadowed legends & colorbars, PNG/BMP export. |
| `src/render_svg_export.lm` | 305 | Crisp SVG 1.1 vector export (rounded linecaps/joins, `<clipPath>`, painter-sorted 3D polygons, subtitle typography), Encapsulated PostScript (EPS), LaTeX/TikZ (PGF), and minimal PDF 1.4 export. |
| `src/interactive_html.lm` | 170 | Self-contained zero-CDN HTML5 interactive viewer (pan/zoom/reset/crosshair guides/Download SVG/cursor readout) and headless interaction controller. |
| `src/realtime_anim.lm` | 159 | Ring-buffer streaming, easing functions, frame animation renderer, GIF89a/APNG/PNG-sequence exporters, and smooth escape-time native LLVM `parallel_eval_grid` (2-arg `thread.spawn`). |
| `src/lib.lm` | 244 | Unified public API facade re-exporting all 17 submodules. |

## Performance (Native LLVM)

Measured on Windows with `lumen build --backend llvm` (`Lumen 0.90.0`), timed via `datetime.monotonic_ns()`. The visual overhaul adds proportional SDF vector typography, capsule AA lines, Gouraud + Blinn-Phong 3D shading, bilinear unit-circle complex domain coloring with AA modulus rings, and smooth escape-time fractals (SVG stays ~2.6 ms):

| Operation | Time (v2) | Output |
| --- | --- | --- |
| 2D `sin(x)` `640×480` PNG | `435.14 ms` | `39,176 B` |
| 2D `sin(x)` `640×480` SVG | `2.62 ms` | `5,290 B` |
| 3D `32×32` Gouraud Viridis surface PNG | `965.71 ms` | `287,398 B` |
| Complex domain `f(z)=z²` PNG (AA rings) | `1,634.60 ms` | `554,359 B` |
| Mandelbrot `200×160` (4 native OS threads, smooth) | `167.33 ms` | `160` rows |
| LTTB downsampling (`5,000 → 200` points, v1 `data_io.lm`) | `2.00 ms` | `200` points |

## Verification

```powershell
lumen pkg check .            # pkg lumen_plot v0.1.0 OK (18 file(s))
lumen test --all-backends    # 3 file(s) passed; 0 failed (121.32s) across interp, vm, llvm, asm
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
