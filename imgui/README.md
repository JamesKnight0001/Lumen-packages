# imgui

Pure Lumen immediate-mode GUI library ported from [ocornut/imgui](https://github.com/ocornut/imgui) `v1.92.9b` (MIT, commit `f1cc2ae15e53a861a874c3034aae6798fde194ab`), organized into:

- **a) Core** (`src/types.lm`, `src/draw.lm`, `src/font.lm`, `src/context.lm`): context, IO input state, CRC32C ID stack, layout cursor, indexed draw lists with clip rects, and font atlas backed by `stb_rect_pack` + `stb_truetype` (plus a built-in 5×7 ASCII bitmap fallback).
- **b) Windows & widgets** (`src/windows.lm`, `src/widgets.lm`): windows (title bar, collapse, move, resize grip, clipping), scrolling (wheel + vertical scrollbar drag), child windows, menu bars, menus, popups, text, buttons, checkboxes, radio buttons, selectables, float/int sliders, progress bars, `input_text` (cursor, typing, Backspace/Delete, arrows, Home/End, Enter submit, password mask), combos, trees/collapsing headers, and tables.
- **c) Software renderer** (`src/render.lm`): indexed triangle rasterizer with clip-rect scissoring, UV texturing, alpha blending, BMP (24-bit) output, PNG (RGBA, zlib + CRC32) output, and FNV-1a checksum helper for headless testing without a window.

## Install

```sh
lumen add stb_rect_pack stb_truetype imgui
```

> **Note (Lumen 0.90.0):** When consuming `imgui` via local path dependency in `lumen.toml`, also list `stb_rect_pack` and `stb_truetype` in the root app's `[dependencies]` because transitive path dependencies are not automatically resolved yet.

## Example

```lumen
import imgui as ig

fn main():
    let ctx = ig.create_context()
    ig.set_display_size(ctx, 320, 200)

    ig.new_frame(ctx)
    ig.set_next_window_pos(ctx, 12, 12, ig.COND_ALWAYS)
    ig.set_next_window_size(ctx, 296, 176, ig.COND_ALWAYS)
    if ig.begin_window(ctx, "Lumen ImGui Demo", ig.WIN_MENU_BAR):
        if ig.begin_menu_bar(ctx):
            if ig.begin_menu(ctx, "File"):
                ig.menu_item(ctx, "Quit", "Ctrl+Q", false)
                ig.end_menu(ctx)
            ig.end_menu_bar(ctx)
        ig.text(ctx, "Hello from pure Lumen ImGui!")
        ig.button(ctx, "Action")
        let chk = ig.checkbox(ctx, "Enabled", true)
        let sl = ig.slider_float(ctx, "Gain", 0.5, 0.0, 1.0)
        ig.progress_bar(ctx, sl["value"], "50%")
        if ig.begin_table(ctx, "metrics", 2, ig.TABLE_BORDERS | ig.TABLE_ROW_BG):
            ig.table_setup_column(ctx, "Key")
            ig.table_setup_column(ctx, "Value")
            ig.table_headers_row(ctx)
            ig.table_next_row(ctx)
            ig.table_next_column(ctx)
            ig.text(ctx, "Enabled")
            ig.table_next_column(ctx)
            ig.text(ctx, str(chk["value"]))
            ig.end_table(ctx)
    ig.end_window(ctx)

    let dd = ig.render(ctx)
    let fb = ig.framebuffer_new(320, 200, ig.col32(18, 22, 28, 255))
    ig.render_draw_data(fb, dd, ctx["atlas"], {})
    let bmp = ig.to_bmp(fb)
    let png = ig.to_png(fb)
    print(f"vtx={dd['total_vtx']} idx={dd['total_idx']} bmp_bytes={len(bmp)} png_bytes={len(png)} fnv={ig.framebuffer_fnv1a(fb)}")
```

## Supported features

- Exact Dear ImGui `v1.92.9b` CRC32C `ImHashStr` (including `###` seed reset) and `StyleColorsDark` / `style_light` palettes.
- Indexed `DrawList` command batching with clip-rect stack, texture ID stack, rects, lines, polylines, triangles, convex polygons, circles, text, and images.
- Font atlas with built-in 5×7 ASCII font and `stb_truetype` TTF rasterization packed via `stb_rect_pack` (auto-growing up to 2048×2048).
- Windows (drag move, collapse, resize grip, auto-resize, border, menu bar), child windows, vertical scrollbar + mouse wheel, popups, menus.
- Widgets: `text`, `text_colored`, `text_disabled`, `bullet_text`, `button`, `button_ex`, `small_button`, `invisible_button`, `checkbox`, `radio_button`, `selectable`, `slider_float`, `slider_int`, `progress_bar`, `input_text`, `begin_combo`/`end_combo`/`combo`, `tree_node`/`tree_node_ex`/`tree_pop`, `collapsing_header`, and `begin_table` family.
- Software triangle rasterizer with clip-rect scissoring, alpha blending, BMP and PNG encoders, and FNV-1a pixel checksum.
- Hostile input guards: clamped display size (`1..8192`), max windows (`256`), max ID stack (`128`), max draw vertices (`200000`), max draw commands (`16384`), max framebuffer (`4096×4096`), valid table column range (`1..64`), valid TTF pixel height (`4..256`), mismatched window/widget checks.

## Not supported

- Windowing and GPU backends (Win32/GLFW/SDL/OpenGL/Vulkan/DirectX) — separate packages pending approval.
- Multi-viewport / docking branch features.
- Drag-and-drop payloads, `.ini` layout persistence, clipboard integration, multi-line `InputTextMultiline`, text selection ranges, undo/redo.
- Color picker (`ColorEdit`/`ColorPicker`), plots (`PlotLines`/`PlotHistogram`), tab bars, list clipper, keyboard/gamepad nav cursor, anti-aliased fringe stroke generation, rounded corners rendering, bilinear atlas sampling.
- Horizontal scrollbar interaction (flag defined, vertical scrollbar implemented).

## Verification & upstream ground truth

All `hash_str` CRC32C outputs (`""`, `"Hello"`, `"Button##1"`, `"Label###ID"` == `"ID"`, `"MyWin"`, seeded `"World"`), `StyleColorsDark` `color_float4_to_u32` values, and frame vertex count baseline were verified against compiled upstream Dear ImGui `v1.92.9b` (`f1cc2ae15e53a861a874c3034aae6798fde194ab`).

## Performance

100 frames of a window containing text, button, checkbox, slider, and a 20-row × 3-column bordered table (`640×480` display):

| Implementation | Time (100 frames) | Total vertices | Relative |
| --- | --- | --- | --- |
| Dear ImGui `v1.92.9b` (C++, `clang++ -O2`) | 2.069 ms | 92,758 | 1.00x |
| Lumen `imgui` (native LLVM, 0.90.0) | 114 ms | 103,792 | 55.1x slower |
| Lumen `imgui` (bytecode VM, 0.90.0) | 446 ms | 103,792 | 215.6x slower |
