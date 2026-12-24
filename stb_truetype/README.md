# stb_truetype

Pure Lumen TrueType font parser, outline extractor, and anti-aliased glyph rasterizer ported from [nothings/stb](https://github.com/nothings/stb) `stb_truetype.h` `v1.28` (MIT / Public Domain, commit `21866938dc8288aec83f31bb02e655a0d3847cd7`).

## Install

```sh
lumen add stb_truetype
```

## Example

```lumen
import stb_truetype as tt
import bytes

fn main():
    let ttf_hex = "000100000008008000030000636d6170000000000000008c00000044676c796600000000000000d000000098686561640000000000000168000000366868656100000000000001a000000024686d747800000000000001c4000000146b65726e00000000000001d8000000186c6f636100000000000001f0000000186d61787000000000000002080000002200000001000300010000000c000400380000000a000800020002002000410042004fffff0000002000410042004fffffffe1ffc1ffc2ffb400010000000000000000000000010032000001c202bc00030000010101010032000001900000000002bc0000fd440000000100320000022602bc00020000010101003200fa00fa000002bcfd44000000000100000000025802bc000700000100010001000100012c012c00000000fed4fed40000000000000000015e015e00000000fea2fea20000ffff0000000002bc02bc0023000200000000000300030064000000000001000000010000000000005f0f3cf5000003e8000000000000000000000000000000000000000002bc02bc000000000000000100000000000100000320ff38006402bc00000000000000010000000000000000000000000000000501f40032012c000002580032028a000002bc000000000001000000140001000100020000000000020003ffce000000000000002400000024000000440000007c00000098000100000005001000040010000400010000000000000000000000000000000200020000"
    let data = bytes.from_hex(ttf_hex)
    let font = tt.init_font(data)
    let vm = tt.get_font_vmetrics(font)
    let scale = tt.scale_for_pixel_height(font, 14.0)
    print(f"ascent={vm['ascent']} descent={vm['descent']} kern(A,O)={tt.get_codepoint_kern_advance(font, 65, 79)}")
    let bmp = tt.get_codepoint_bitmap(font, scale, scale, 65)
    let ramp = " .:-=+*#%@"
    for y in 0..bmp["height"]:
        let row = ""
        for x in 0..bmp["width"]:
            let v = bmp["pixels"][y * bmp["width"] + x]
            row = row + ramp[(v * 9) / 255]
        print(row)
```

## Supported features

- Public API: `get_number_of_fonts`, `get_font_offset_for_index`, `init_font`, `find_glyph_index`, `scale_for_pixel_height`, `scale_for_mapping_em_to_pixels`, `get_font_vmetrics`, `get_font_bbox`, `get_glyph_hmetrics`, `get_codepoint_hmetrics`, `get_glyph_kern_advance`, `get_codepoint_kern_advance`, `get_glyph_box`, `get_glyph_bitmap_box`, `get_glyph_bitmap_box_subpixel`, `get_glyph_shape`, `get_glyph_bitmap`, `get_glyph_bitmap_subpixel`, `get_codepoint_bitmap`.
- Single TTF and TrueType Collection (`ttcf`) offsets.
- `cmap` formats `0`, `4`, `6`, `12`, and `13`; `loca` 16-bit and 32-bit offsets; `kern` format `0` binary search.
- Simple glyph outlines (on-curve and off-curve quadratic Bézier midpoint synthesis) and compound glyphs (2×2 affine transform + offset, recursion depth limit `16`).
- Anti-aliased grayscale (`0..255`) scanline rasterization with 8× vertical oversampling and recursive quadratic Bézier flattening.
- Hostile input guards: bounds-checked big-endian table reads, rejects `OTTO` (CFF) cleanly, checks `loca` bounds, caps compound glyph depth at `16`, caps bitmap dimensions at `4096×4096`.

## Not supported

- CFF / OpenType (`OTTO`) outlines (raises an error).
- `GPOS` kerning tables and TrueType hinting bytecode interpreter.
- Signed Distance Field rendering (`stbtt_GetGlyphSDF`).
- Built-in atlas packing (`stbtt_PackBegin` — compose with the `stb_rect_pack` package instead).
- `cmap` formats `2`, `8`, `10`, and `14`.

## Verification & upstream ground truth

All metrics, bounding boxes, glyph vertex counts, kerning values, and rasterized bitmap checks in `tests/stb_truetype_test.lm` were verified against compiled upstream `stb_truetype.h v1.28` (`21866938dc8288aec83f31bb02e655a0d3847cd7`) using both an original embedded 556-byte TrueType font and `C:\Windows\Fonts\consola.ttf` (`asc=1521 desc=-527 gap=350 gA=4 advA=1126 lsbA=10 nvertsA=13 total_px=134795`).

## Performance

Rasterizing 94 ASCII glyphs (`'!'..'~'`) at 32px from `consola.ttf` (`134,795` total pixels), repeated 5 times:

| Implementation | Time (5 runs) | Relative |
| --- | --- | --- |
| `stb_truetype.h v1.28` (C, `clang -O2`) | 3.953 ms | 1.00x |
| Lumen `stb_truetype` (native LLVM, 0.90.0) | 759 ms | 192x slower |
| Lumen `stb_truetype` (bytecode VM, 0.90.0) | 1832 ms | 463x slower |
