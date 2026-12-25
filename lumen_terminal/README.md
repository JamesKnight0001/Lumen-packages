# Lumen Terminal (`lumen_terminal`) v0.1.0

Professional pure-Lumen rich terminal formatting, ANSI truecolor styling, Rich markup, Unicode cell-width layout, publication-grade tables, trees, charts, 12-language syntax highlighting, Markdown rendering, progress/spinners, HTML/SVG terminal screenshot export, interactive prompts, optional dynamic Windows `kernel32.dll` `cffi` raw console driver, and Textual-style double-buffered TUI primitives.

Zero external dependencies. 13 cohesive modules (46–457 lines each), verified across `interp`, `vm`, `llvm`, and `asm`.

## Reference & License

- **Reference semantics:** Python **Rich** `15.0.0` (MIT) and **Textual** (MIT). Unicode `cell_len` verified directly against `rich 15.0.0` (`"hi" -> 2`, `"你好" -> 4`, `"世界a" -> 5`).
- **License:** MIT — see [LICENSE](LICENSE).

## Quick Start

```lumen
import lumen_terminal as term

fn main():
    let con = term.console_new(80, 24, "", "tokyo_night", true)
    let cs = con["color_system"]
    term.console_print(con, term.gradient_banner("LUMEN STUDIO", "Truecolor · Unicode · TUI", ["#38bdf8", "#818cf8", "#f472b6"], 64, cs))
    term.console_print(con, term.render_markup("[bold #7aa2f7]Status:[/] [bold #34d399]READY[/]", cs))
    term.console_print(con, term.syntax_panel("fn hi():\n    return 42", "lumen", "hello.lm", "tokyo_night", true, [2], 64, cs))
```

Run checks, tests, and the full visual showcase:

```powershell
lumen pkg check .
lumen test --all-backends
lumen run examples\demo.lm
```

## Supported Features (13 Modules)

| Module | Lines | Capabilities |
| --- | ---: | --- |
| `src/color.lm` | 407 | Truecolor RGB, hex (`#RGB`/`#RRGGBB`), `rgb()`, `color(N)`, 50+ ANSI/CSS named colors, Rich/xterm-256 & ANSI-16 quantization, gradients (`color_lerp`, `sample_gradient`), WCAG contrast (`contrast_ratio`, `auto_fg_for_bg`), `NO_COLOR`/`FORCE_COLOR`/`COLORTERM`/`WT_SESSION`/`isatty` detection. |
| `src/style.lm` | 457 | Full SGR attributes (bold/dim/italic/underline/double/blink/reverse/conceal/strike/overline) + OSC-8 clickable links, Rich markup parser (`[bold #7aa2f7]...[/]`, `\[` escapes, theme tags), `gradient_text`, 5 curated themes (`tokyo_night`, `catppuccin`, `dracula`, `nord`, `gruvbox`). |
| `src/cells.lm` | 229 | UTF-8 decoder, `cp_width` (East Asian Wide / CJK / Hangul / Emoji / zero-width), CSI/OSC ANSI stripper & tokenizer, ANSI-preserving `truncate_cells`, `pad_cells`, `fit_cells`, and `wrap_lines`. |
| `src/box.lm` | 46 | 16 Rich-style box presets (`square`, `rounded`, `heavy`, `heavy_head`, `double`, `double_edge`, `minimal`, `minimal_heavy_head`, `minimal_double_head`, `simple`, `simple_head`, `horizontals`, `ascii`, `ascii2`, `markdown`, `none`). |
| `src/layout.lm` | 295+ | `panel` (title/subtitle/align/padding/expand), `rule`, `badge`, `callout` (`info`/`success`/`warning`/`error`/`tip`), `gradient_banner`, `side_by_side`, `columns`, `align_text`, `padding`, red/green `unified_diff`. |
| `src/table.lm` | 234 | `table_new` with 16 box styles, title/caption/header/footer/sections, zebra striping, proportional width shrink, ANSI + CJK alignment, multi-line nested cells, `kv_table`. |
| `src/widgets.lm` | 234 | `tree` (`├──`/`└──`/`│`), gradient `sparkline` (`▁..█`), eighth-block fractional `bar_fractional` & `bar_chart` (`▏..▉█`), auto-threshold `meter`, colorized `pretty_data`, framed `render_error` traceback. |
| `src/syntax.lm` | 191 | Tokenizing highlighter for 12 languages (`lumen`, `python`, `rust`, `js`/`ts`, `json`, `toml`, `yaml`, `sql`, `bash`, `html`/`xml`, `css`, `c`/`cpp`) with line numbers, highlighted lines, themes, and `syntax_panel`. |
| `src/markdown_term.lm` | 187 | Headings, inline bold/italic/strike/code/OSC-8 links, fenced code blocks (via `syntax.lm`), blockquotes, bullet/task lists, horizontal rules, and GFM pipe tables (via `table.lm`). |
| `src/progress.lm` | 178 | 12 spinner animations (`dots`, `dots2`, `line`, `arc`, `moon`, `bounce`, `arrow`, `bouncing_bar`, `braille_wave`, `aesthetic`, `pulse`, `toggle`), smooth gradient bars, indeterminate mode, multi-task `Progress` with elapsed/ETA, `step_tracker`. |
| `src/console.lm` | 365+ | `Console` session, ANSI screen/cursor controls, optional dynamic Windows `kernel32.dll` `cffi` driver (VT100 enable, live size, raw mode, non-blocking key/resize events), CLI prompts (`prompt_text`, `prompt_confirm`, `prompt_select`), recording, `export_text`, dark-chrome **`export_html`**, and macOS-chrome **`export_svg`**. |
| `src/tui.lm` | 430 | Double-buffered `Screen` cell canvas, minimal-delta **`screen_diff_ansi`**, 9 widgets (`header`, `footer`, `tabs`, `input`, `button`, `checkbox`, `list`, `static`, `modal`), deterministic `app_step`, and live `app_run_live`. |
| `src/lib.lm` | 145 | Unified public API facade re-exporting all 12 modules. |

## Verification

- `lumen pkg check .` → `pkg lumen_terminal v0.1.0  OK (13 file(s))`
- `lumen test --all-backends` → passed across `interp`, `vm`, `llvm`, and `asm` (including Rich `15.0.0` `cell_len` parity, WCAG 21:1 contrast, markup nesting/escaping, all 16 box styles, 12 syntax langs, Markdown, progress ETA, HTML/SVG export, TUI focus/key handling, minimal ANSI delta, and safe Windows `cffi` open/close).
- `lumen run examples\demo.lm` → renders full 74-column studio dashboard cleanly.

## Not supported

- **POSIX raw mode / `TIOCGWINSZ` / non-blocking stdin & `SIGWINCH`:** Optional live raw console backend currently targets Windows (`kernel32.dll` via dynamic `cffi`); Linux/macOS run cleanly in ANSI output / recorded / headless modes. Reported in `plan/workbench/investigations/2026-12-24-terminal-tui-os-primitives.md`.
- **Full CSS stylesheet parser / Textual DOM selector engine, mouse drag events, Kitty/Sixel inline graphics, and full Unicode 16.0 grapheme-cluster / bidi shaping tables:** `cells.lm` embeds a compact width table covering ASCII, box/braille/block symbols, combining marks, CJK/Hangul, and major emoji blocks.
- **Multi-line block comments (`/* ... */`, triple-quoted Python strings) in `syntax.lm`:** Lexer highlights line-by-line for speed and predictable streaming behavior.
- **Masked password input on POSIX without raw-mode stdlib hook.**
