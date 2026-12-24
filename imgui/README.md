# imgui

Pure Lumen 1:1 port of [ocornut/imgui](https://github.com/ocornut/imgui) `v1.92.9b` (MIT, commit `f1cc2ae15e53a861a874c3034aae6798fde194ab`), exposing exact Dear ImGui C++ PascalCase SDK names and enum constants (`CreateContext`, `GetIO`, `GetStyle`, `Begin`, `End`, `Button`, `ShowDemoWindow`, `ImGuiCol_*`, `ImGuiWindowFlags_*`, etc.) alongside snake_case aliases.

## Module Layout (all files <= 750 lines)

- **Core & SDK** (`src/lib.lm`, `src/enums.lm`, `src/types.lm`, `src/context.lm`):
  - 409 verbatim `v1.92.9b` constants (`ImGuiCol_COUNT = 61`, `ImGuiStyleVar_`, `ImGuiWindowFlags_`, `ImGuiTableFlags_`, `ImGuiTreeNodeFlags_`, `ImGuiTabBarFlags_`, `ImGuiTabItemFlags_`, `ImGuiInputTextFlags_`, `ImGuiColorEditFlags_`, `ImGuiComboFlags_`, `ImGuiSelectableFlags_`, `ImGuiSliderFlags_`, `ImGuiPopupFlags_`, `ImDrawFlags_`, `ImDrawListFlags_`, `ImGuiDragDropFlags_`, `ImGuiKey_`, `ImGuiMod_`).
  - Exact `StyleColorsDark`, `StyleColorsLight`, and `StyleColorsClassic` themes, `ColorConvertRGBtoHSV` / `ColorConvertHSVtoRGB`, CRC32C `ImHashStr`, `ImGuiIO` metrics/flags/clipboard, `PushStyleVar`/`PopStyleVar`, `BeginDisabled`/`EndDisabled`, `BeginGroup`/`EndGroup`, item rect/edit/deactivate queries, Z-order focus layering, and `.ini` `SaveIniSettingsToMemory`/`LoadIniSettingsFromMemory`.
- **DrawList & TextEdit** (`src/draw.lm`, `src/textedit.lm`):
  - Full `ImDrawList` stateful path API (`PathClear`, `PathLineTo`, `PathArcTo`, `PathRect` with per-corner rounding flags, `PathFillConvex`, `PathStroke`), Bezier cubic/quadratic curves, quads, triangles, n-gons, circles, rounded images, `ImDrawListSplitter` channels, and anti-aliased fringe stroke generation.
  - Pure-Lumen `imstb_textedit` (`textedit.lm`): single-line and multi-line cursor, Shift selection, Ctrl word jump, Home/End, Ctrl+A select all, clipboard copy/cut/paste, and 64-step undo/redo stacks.
- **Font Atlas** (`src/font.lm`): built-in 5×7 ASCII bitmap font and `stb_truetype` TTF rasterization (`AddFontFromMemoryTTF`) packed via `stb_rect_pack`, `GetTexDataAsRGBA32`, `GetTexDataAsAlpha8`, and word wrapping.
- **Windows & Widgets** (`src/windows.lm`, `src/widgets.lm`, `src/widgets_extra.lm`, `src/tabs.lm`, `src/demo_window.lm`):
  - Windows (title bar, collapse, move, resize grip, auto-resize, bg alpha, horizontal & vertical scrollbars + wheel, focus tracking, child windows, menu bars, popups, modals with `ModalWindowDimBg`, context menus).
  - Widgets: `Text`/`TextColored`/`TextDisabled`/`Bullet`/`BulletText`/`SeparatorText`, `Button`/`SmallButton`/`InvisibleButton`, `Checkbox`, `RadioButton`, `Selectable`, `SliderFloat`/`SliderInt`/`SliderFloat2..4`/`SliderAngle`/`VSliderFloat`, `DragFloat`/`DragInt`/`DragFloat2..4`, `InputFloat`/`InputInt`, `InputText` (wired to `textedit.lm` with selection highlight, clipboard, undo/redo, decimal/uppercase/password/read-only), `InputTextMultiline`, `ProgressBar`, `Combo`, `ColorButton`/`ColorEdit3..4`/`ColorPicker3..4`, `PlotLines`/`PlotHistogram`, `TreeNode`/`TreeNodeEx`/`CollapsingHeader`.
  - Tables: `BeginTable` with `TableSetupColumnEx`, `TableSetBgColor`, `TableGetSortSpecs` (clickable sort triangles), and interactive column resize dividers.
  - Tabs, tooltips, drag-and-drop (`BeginDragDropSource`/`SetDragDropPayload`/`AcceptDragDropPayload`), `ImGuiListClipper`, and `ShowDemoWindow`.
- **Renderers & Backends** (`src/render.lm`, `src/backend_win32.lm`, `src/backend_opengl3.lm`):
  - Pure-Lumen headless software triangle rasterizer with clip-rect scissoring, nearest-neighbor and bilinear sampling (`render_draw_data_ex`), alpha blending, 24-bit BMP and RGBA PNG encoders, and FNV-1a checksum.
  - Dynamic `cffi.dlopen`/`dlsym`/`call_raw` Win32 + OpenGL backends (zero static link deps, zero `extern "C"` blocks, works across `interp`, `vm`, `llvm`, and `asm` with zero extra linker flags; uses Dear ImGui's real 20-byte interleaved `ImDrawVert` vertex-array buffers + `glLoadMatrixf` orthographic projection).

## Install

```sh
lumen add stb_rect_pack stb_truetype imgui
```

> **Note (Lumen 0.90.0):** When consuming `imgui` via local path dependency in `lumen.toml`, also list `stb_rect_pack` and `stb_truetype` in the root app's `[dependencies]` because transitive path dependencies are not automatically resolved yet.

## Examples

| File | Description | Run command |
| --- | --- | --- |
| `examples/demo.lm` | Headless software render to BMP & PNG (used by CI / `verify.ps1`) | `lumen run examples\demo.lm` |
| `examples/notes_app.lm` | Interactive Notes app (sidebar, search, tag/pinned filters, accent color bar, multiline editor with undo/redo/clipboard, delete modal, themes) | `lumen run examples\notes_app.lm` |
| `examples/dashboard.lm` | Live System Monitor Dashboard (tabbed layout, rolling `PlotLines`/`PlotHistogram`, progress bars, sortable/resizable process table, style editor) | `lumen run examples\dashboard.lm` |
| `examples/win32_gl_demo.lm` | Live Win32 + OpenGL window running `ShowDemoWindow` | `lumen run examples\win32_gl_demo.lm` |

Headless software render (`examples/demo.lm`):

```lumen
import imgui as ig

fn main():
    let ctx = ig.CreateContext()
    ig.set_display_size(ctx, 320, 200)
    ig.NewFrame(ctx)
    ig.SetNextWindowPos(ctx, 12, 12, ig.ImGuiCond_Always)
    ig.SetNextWindowSize(ctx, 296, 176, ig.ImGuiCond_Always)
    if ig.Begin(ctx, "Lumen ImGui Demo", ig.ImGuiWindowFlags_MenuBar):
        ig.Text(ctx, "Hello from pure Lumen ImGui v1.92.9b!")
        let _ = ig.Button(ctx, "Action")
    ig.End(ctx)
    let dd = ig.Render(ctx)
    let fb = ig.framebuffer_new(320, 200, ig.col32(18, 22, 28, 255))
    ig.render_draw_data(fb, dd, ctx["atlas"], nil)
    print(len(ig.to_png(fb)))
```

## Not supported

- Non-Windows windowing/GPU backends (X11/Wayland/Cocoa/GLFW/SDL/Vulkan/Metal/DirectX).
- Docking & multi-viewport branch features.
- Programmable GLSL 3.30 shader pipeline in `backend_opengl3.lm` (uses fixed-function vertex arrays + `glLoadMatrixf` over `opengl32.dll` for universal Windows support with zero external SDK installs).
- Full keyboard/gamepad navigation cursor graph across arbitrary widget grids.
- Multi-column table cell spanning, frozen scroll rows/columns, and reorderable columns.
- Some niche `imgui_demo.cpp` sections (memory editor, node/canvas examples, advanced log filtering).
- OS clipboard interop (`SetClipboardText`/`GetClipboardText` use in-context `io["ClipboardText"]` storage).

## Verification & upstream ground truth

CRC32C `ImHashStr` hashes, all 61-slot `StyleColorsDark` / `StyleColorsLight` / `StyleColorsClassic` theme values, and `ColorConvertRGBtoHSV`/`ColorConvertHSVtoRGB` outputs were verified against compiled upstream Dear ImGui `v1.92.9b` (`f1cc2ae15e53a861a874c3034aae6798fde194ab`). Tests cover all core widgets, `textedit`, AA DrawList paths/channels, tabs, color pickers, plots, drag-and-drop, modals, sortable tables, `ShowDemoWindow`, GPU 20-byte `ImDrawVert` packing, and hostile inputs across `interp`, `vm`, `llvm`, and `asm`.

## Performance

Baseline 100 frames of window + text + button + checkbox + slider + 20-row × 3-column bordered table (`640×480` display):

| Implementation | Time (100 frames) | Total vertices | Relative |
| --- | --- | --- | --- |
| Dear ImGui `v1.92.9b` (C++, `clang++ -O2`) | 2.069 ms | 92,758 | 1.00x |
| Lumen `imgui` (native LLVM, 0.90.0) | 114 ms | 103,792 | 55.1x slower |
| Lumen `imgui` (bytecode VM, 0.90.0) | 446 ms | 103,792 | 215.6x slower |
