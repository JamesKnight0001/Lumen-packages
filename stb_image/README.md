# stb_image

Pure Lumen image decoder (PNG, BMP, TGA, PNM) ported from [nothings/stb](https://github.com/nothings/stb) `stb_image.h` `v2.34` (MIT / Public Domain, commit `21866938dc8288aec83f31bb02e655a0d3847cd7`).

## Install

```sh
lumen add stb_image
```

## Example

```lumen
import stb_image as stbi
import bytes

fn main():
    # Valid 1x1 RGBA PNG: pixel = (255, 128, 64, 204)
    let png = bytes.from_hex("89504e470d0a1a0a0000000d49484452000000010000000108060000001f15c4890000000d49444154789c63f8dfe070060006cd028c19037d230000000049454e44ae426082")
    let info = stbi.info_from_memory(png)
    print(f"info: {info['width']}x{info['height']} channels={info['channels']}")
    let img = stbi.load_from_memory(png, 4)
    let px = img["pixels"]
    print(f"pixel[0]: ({px[0]}, {px[1]}, {px[2]}, {px[3]})")
```

## Supported features

- Public API: `info_from_memory`, `load_from_memory(data, desired_channels = 0)`, `info(path)`, `load(path, desired_channels = 0)`, `flip_vertically(img)`.
- **PNG**: color types `0` (grayscale), `2` (RGB), `3` (indexed palette `PLTE` + optional `tRNS`), `4` (gray+alpha), `6` (RGBA); bit depths `1`, `2`, `4`, `8`; all 5 scanline filter types (None, Sub, Up, Average, Paeth); chunk CRC-32 validation via `crypto.crc32`; zlib decompression via `compress.zlib_decompress`.
- **BMP**: 24-bit BGR and 32-bit BGRA, bottom-up and top-down, 4-byte row padding, uncompressed (`0`) and `BI_BITFIELDS` (`3`).
- **TGA**: uncompressed (`2`, `3`) and RLE-compressed (`10`, `11`), 8/24/32 bpp, top-left and bottom-left origin.
- **PNM**: binary `P5` (PGM) and `P6` (PPM) with comments and `maxval = 255`.
- Channel conversion (`desired_channels = 1, 2, 3, 4`) using `stb_image.h`'s exact luminance formula `(77*r + 150*g + 29*b) >> 8`.
- Hostile input guards: max dimension `16,384`, max pixel count `16,777,216` (checked before allocation), strict truncation checks, PNG CRC verification, PNG filter validation, TGA RLE overflow checks.

## Not supported

- JPEG, GIF, PSD, HDR, PIC, and PNM ASCII formats (`P1`–`P3`).
- Interlaced (Adam7) PNG and 16-bit PNGs.
- RLE-compressed and 1/4/8-bit paletted BMPs.
- Color-mapped TGA images.
- Floating-point HDR loading (`stbi_loadf`) and vertical-flip global toggle (use `flip_vertically(img)` explicitly).

## Verification & upstream ground truth

All 16 pixel FNV-1a checksums in `tests/stb_image_test.lm` (including all 5 PNG filter types, indexed+tRNS, 24-bit BMP, uncompressed/RLE/grayscale TGA, P5/P6 PNM, channel conversions, and the 256×256 RGBA PNG `fnv=1392235973`) were verified directly against compiled upstream `stb_image.h v2.34` (`21866938dc8288aec83f31bb02e655a0d3847cd7`).

## Performance

Decoding a 256×256 RGBA PNG (`48,380` compressed bytes -> `262,144` decoded bytes) 20 times from memory (after 1 warmup decode):

| Implementation | Time (20 decodes) | Relative |
| --- | --- | --- |
| `stb_image.h v2.34` (C, `clang -O2`) | 68.872 ms | 1.00x |
| Lumen `stb_image` (bytecode VM, 0.90.0) | 5407 ms | 78.5x slower |
| Lumen `stb_image` (native LLVM, 0.90.0) | 5682 ms | 82.5x slower |

Note: Current PNG unfiltering builds a managed Lumen `list` byte-by-byte (`5.2M` pushes across 20 decodes), which dominates both VM and LLVM time. Switching the unfilter output buffer to `bytes.buf_*` is a straightforward future optimization.
