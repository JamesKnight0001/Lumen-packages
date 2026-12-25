# Lumen View (`lumen_view`)

Interactive desktop window viewer (Win32 + OpenGL3 via Dear ImGui) and headless software preview for `lumen_image` and `lumen_plot`.

Keeping the GUI viewer in a dedicated package lets `lumen_image` and `lumen_plot` stay zero-dependency and headless for servers, CI, and non-Windows platforms while giving desktop users a Matplotlib/Pillow-style `show()` window.

## Dependencies

Declares in `lumen.toml`:
- `imgui` (Dear ImGui v1.92.9b port with dynamic `cffi` Win32 + OpenGL3 backends)
- `stb_rect_pack` & `stb_truetype` (listed explicitly due to Lumen 0.90.0 transitive path-dependency issue `bugs/2026-12-24-transitive-path-dep-not-resolved.md`)
- `lumen_image`
- `lumen_plot`

> **Note on auto-install:** Lumen 0.90.0's `lumen add` / `lumen install` already installs transitive `[dependencies]` recursively when packages use registry SemVer specs (e.g. `imgui = "^0.1.0"`). During local repo development before these packages are published to `main`, `lumen.toml` uses sibling `path = "../..."` entries; once published to the registry on `main`, switching those lines to `"^0.1.0"` enables single-command `lumen add lumen_view`.

## Quick Start

```lumen
import math
import lumen_plot as lp
import lumen_image as li
import lumen_view as lv

fn main():
    let fig = lp.figure_new(800, 520, lp.theme_dark())
    lp.set_figure_title(fig, "sin(x)")
    let ax = lp.add_subplot(fig, 1, 1, 1)
    lp.plot_func(ax, math.sin, -3.14, 3.14, 160, "sin(x)", nil, 2.2)
    lv.show(fig)              # opens live interactive plot window

    let img = li.open_file("photo.png")
    lv.show(img)              # opens live interactive image window
```

Run the headless demo (CI-safe) or the live desktop gallery:

```powershell
lumen run examples\demo.lm
lumen build --backend llvm examples\live_viewer.lm -o live_viewer.exe
.\live_viewer.exe
```

## Features

- **`show(obj, opts)`** — auto-detects `lumen_image`/RGBA buffer or `lumen_plot` figure.
- **`show_image(img, opts)` / `show_image_path(path, opts)` / `show_rgba(w, h, pixels, opts)`** — live image window with alpha checkerboard toggle, `Nearest` / linear filtering toggle, pixel `(px, py)` + `RGBA(r,g,b,a)` swatch inspector, and `Save PNG`.
- **`show_plot(fig, opts)`** — live plot window with crosshair overlay, live 2D data `(x, y)` coordinate readout (linear & log scales), `Re-render`, `Save PNG`, `Save SVG`, and `Save HTML`.
- **`show_gallery(items, opts)`** — step through mixed lists of images and plots with `< Prev` / `Next >` reusing the OpenGL texture buffer.
- **Pan & zoom:** drag to pan, scroll wheel to zoom anchored at the cursor, `Fit`, `100%`, `Zoom +`, `Zoom -`.
- **`render_viewer_headless(obj, opts)`** — renders the exact viewer UI + embedded texture through Dear ImGui's software rasterizer (works on `interp`, `vm`, `llvm`, and `asm` with no display).
- **Smoke-test option:** pass `{"max_frames": N}` to `show*` to exit automatically after `N` rendered frames and verify clean shutdown of the GL texture, GL context, and Win32 window.

## Verification

```powershell
lumen pkg check .
lumen test --all-backends
lumen run examples\demo.lm
```

## Not supported

- **Non-Windows live window backends:** Live `show*` currently targets Windows via `imgui`'s Win32 + OpenGL3 `cffi` backends (Linux/macOS X11/Wayland/Cocoa backends are not yet ported). Headless `render_viewer_headless` works on all platforms.
- **Live 3D camera orbit inside the window:** 3D plots are viewed as rasterized textures with pan/zoom and `Re-render` (no interactive GLSL orbit mesh yet).
- **Keyboard shortcuts:** Gallery cycling and zoom currently use toolbar/menu controls and mouse drag/wheel.
- **Downstream transitive path deps:** Until Lumen resolves transitive `path` dependencies automatically, downstream apps referencing `lumen_view` by `path` must also list `imgui`, `stb_rect_pack`, `stb_truetype`, `lumen_image`, and `lumen_plot` in their `lumen.toml`.

## License

MIT — see [LICENSE](LICENSE).
