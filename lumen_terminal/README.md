# Lumen Terminal (`lumen_terminal`) v0.2.0

Super-aesthetic pure-Lumen rich terminal formatting and **reactive TUI framework** modeled after Python **Rich** `15.0.0`, **Textual**, and **Ratatui** — with zero external dependencies.

18 cohesive modules (45–671 lines each), verified across `interp`, `vm`, `llvm`, and `asm`.

## What's New in v0.2.0

- **Fixed Windows UTF-8 Mojibake (`ГöÇГöé`):** `win_console_open()` / `win_enable_utf8()` / `enable_utf8_console()` switch Windows Console output & input codepages to **CP65001 (UTF-8)** automatically (restoring originals on `win_console_close()`), and `console_new()` enables UTF-8 + VT100 on interactive Windows TTYs.
- **Full Windows Mouse & Modifier Input (`win_poll_events`):** Batch event drain supporting left/right/middle clicks, double-clicks, drags, hover motion, scroll wheel, `Shift+Tab`, `Ctrl+A..Z` (`Ctrl+P`, `Ctrl+T`, `Ctrl+C`, etc.), `Alt+*`, `Home`/`End`/`PgUp`/`PgDn`/`Insert`/`Delete`/`F1`–`F12`, and UTF-16 BMP characters. Disables QuickEdit while in raw mode so mouse clicks reach your app.
- **Braille 2×4 Sub-Pixel & Half-Block Canvases (`src/canvas.lm`):** Smooth dual-series line/area charts with subtle stippled gradient fill, scatter plots, circles, lines, **radial circular arc gauges**, animated shimmer text, and aurora divider bars using pure-Lumen UTF-8 encoding.
- **Upgraded Compositor Screen (`src/screen.lm`):** Full per-cell SGR attributes (`bold`/`dim`/`italic`/`underline`/`strike`/`reverse`), wide CJK continuation cells, clipping stack, alpha dimming scrim behind modals/palettes, translucent drop shadows, **gradient pill-badge borders**, full truecolor **ANSI-to-Screen blitter**, **`DEC 2026` synchronized delta ANSI** rendering, and pixel-accurate **HTML/SVG export** (with 1ch-locked Braille/symbol glyphs and SVG cell background `<rect>`s).
- **Reactive Engine (`src/reactive.lm`):** Signals/Store (`store_new`/`get`/`set`/`batch`/`watch`/`computed`), easing curves, tweens, critically-damped **spring physics**, stacked animated **Toast notifications**, **constraint-based responsive Flexbox/Dock/Grid layout** (`c_fixed`, `c_pct`, `c_fr`, `c_minmax`, breakpoints `compact`/`medium`/`wide`), z-indexed mouse hit-testing, and fuzzy command matching.
- **19 Interactive Aesthetic Widgets (`src/tui_widgets.lm` + `src/tui_controls.lm`):** `header` (shimmer aurora bar + pulsing LIVE badge), `footer` (key-cap chips), `tabs` (underlined + badges + hover), `kpi` (value + delta + mini Braille area trend), `chart` (Braille 2×4), `gauge` (spring radial ring / fractional bar), `datatable` (sticky header + click/`s` sort + zebra + scrollbar), `list`, `tree` (collapsible folders), `input` (cursor left/right/Home/End/Delete/password/error), `button` (variants + hover), `switch`, `checkbox`, `slider` (click/drag), `select`, `log` (ANSI tail viewport + scrollbar), `rich` (embeds any Rich table/syntax/markdown/half-block art), **`palette` (`Ctrl+P` fuzzy Command Palette)**, **`modal`** (focus trap + scrim + shadow), and stacked **bottom-right Toasts**.
- **10 Elevated Designer Themes (`src/style.lm`):** `tokyo_night`, `catppuccin`, `rose_pine`, `vesper`, `synthwave_84`, `ocean_glass`, `dracula`, `nord`, `gruvbox`, and `github_light` with full surface elevation tokens (`bg_deep`, `bg`, `surface`, `surface_hi`, `overlay`, `border_focus`, `grad`, `chart_palette`).

## Quick Start

```powershell
lumen pkg check .
lumen test --all-backends
lumen run examples\demo.lm              # truecolor dashboard snapshot
lumen run examples\demo.lm -- --live    # interactive 30 FPS mouse + keyboard app
lumen run examples\demo.lm -- --export  # saves HTML + SVG screenshots to out/
```

```lumen
import lumen_terminal as term

fn main():
    let _ = term.enable_utf8_console()
    let app = term.app_new("Pulse", 104, 28, "tokyo_night")
    term.app_add(app, term.w_header("LUMEN PULSE", "Ctrl+P Palette · Ctrl+T Theme"), 0, 0, 104, 2, false)
    term.app_add(app, term.w_kpi("THROUGHPUT", "14.8k/s", "+18.4%", true, [12, 18, 22, 29, 34]), 1, 3, 32, 5, false)
    term.app_push_toast(app, "success", "Ready", "CP65001 UTF-8 active")
    term.app_run_live(app, 0, "truecolor", 30)
```

## Reference & License

- **Reference semantics:** Python **Rich** `15.0.0` (MIT), **Textual** (MIT), and **Ratatui** (MIT). Unicode `cell_len` verified directly against `rich 15.0.0` (`"hi" -> 2`, `"你好" -> 4`, `"世界a" -> 5`).
- **License:** MIT — see [LICENSE](LICENSE).

## Module Layout (18 Modules)

| Module | Purpose |
| --- | --- |
| `src/color.lm` | Truecolor RGB, hex, 256/16 quantization, WCAG 21:1 contrast, gradients, color-depth detection |
| `src/style.lm` | SGR/OSC-8 styles, Rich markup parser, `gradient_text`, **10 elevated themes** |
| `src/cells.lm` | UTF-8 decoder, `cp_width`, ANSI stripper/tokenizer, ANSI-safe pad/truncate/wrap |
| `src/box.lm` | 16 Rich-style box presets |
| `src/layout.lm` | `panel`, `rule`, `badge`, `callout`, `gradient_banner`, `side_by_side`, `columns`, `unified_diff` |
| `src/table.lm` | Multi-line ANSI/CJK tables with header/footer/sections/zebra/proportional shrink, `kv_table` |
| `src/widgets.lm` | Rich `tree`, `sparkline`, `bar_fractional`, `bar_chart`, `meter`, `pretty_data`, `render_error` |
| `src/syntax.lm` | 12-language tokenizing syntax highlighter + `syntax_panel` |
| `src/markdown_term.lm` | Headings, inline formatting, task lists, GFM tables, fenced syntax blocks |
| `src/progress.lm` | 12 spinners, gradient progress bars, ETA, `step_tracker` |
| `src/console.lm` | Windows UTF-8 CP65001 + VT100 + mouse/modifier `cffi` driver, `DEC 2026`, prompts, HTML/SVG export |
| `src/canvas.lm` | **Braille 2×4 sub-pixel canvas**, half-block `▀` canvas, `ring_gauge`, `shimmer_text`, `aurora_bar` |
| `src/screen.lm` | **Upgraded compositor**: clip stack, wide CJK, scrim, drop shadow, gradient boxes, ANSI blitter, diff |
| `src/reactive.lm` | **Reactive store** (watchers + computed), easing/tweens/springs, toasts, constraint layout, fuzzy match |
| `src/tui_widgets.lm` | Widget constructors + header/footer/tabs/kpi/chart/gauge/datatable/list/tree renderers |
| `src/tui_controls.lm` | Input/button/switch/checkbox/slider/select/log/static/rich/palette/modal/toast renderers + key/mouse |
| `src/tui.lm` | Reactive `App` shell (`Ctrl+P` palette, `Ctrl+T` 10-theme switcher, resize reflow, 30 FPS sync loop) |
| `src/lib.lm` | Public API facade re-exporting all modules |

## Verification

- `lumen pkg check .` → `pkg lumen_terminal v0.2.0  OK (18 file(s))`
- `lumen test --all-backends` → passed across `interp`, `vm`, `llvm`, and `asm`
- `lumen run examples\demo.lm -- --export` → verified visually via headless Chromium/Edge screenshots of `out/showcase_dashboard.html` and `out/showcase_palette.html`

## Not supported

- **POSIX raw mode / `TIOCGWINSZ` / non-blocking stdin & `SIGWINCH`:** Optional live raw/mouse console backend targets Windows (`kernel32.dll` via dynamic `cffi`); Linux/macOS run cleanly in ANSI output, recorded, and headless modes. Reported in `plan/workbench/investigations/2026-12-24-terminal-tui-os-primitives.md`.
- **Full CSS stylesheet parser, Kitty/Sixel inline graphics, and full Unicode 16.0 grapheme-cluster/bidi shaping tables:** `cells.lm` covers ASCII, box/braille/block symbols, combining marks, CJK/Hangul, and major emoji blocks.
- **Multi-line block comments (`/* ... */`, triple-quoted Python strings) in `syntax.lm`.**
