# Lumen Image (`lumen_image`)

Comprehensive pure-Lumen image processing, codec, drawing, SVG, metadata, animation, and analysis library with **zero external dependencies**.

Designed to run across the interpreter, bytecode VM, native LLVM, and ASM backends while staying strictly modular (17 source files, all `<= 739` lines).

## Quick Start

```lumen
import lumen_image as li

fn main():
    let svg = "<svg viewBox=\"0 0 120 80\"><rect x=\"4\" y=\"4\" width=\"112\" height=\"72\" rx=\"10\" fill=\"#1e293b\"/><circle cx=\"34\" cy=\"40\" r=\"20\" fill=\"#38bdf8\"/><text x=\"60\" y=\"46\" font-size=\"14\" fill=\"white\">LUMEN</text></svg>"
    let card = li.svg_rasterize(svg, 120, 80, [15, 23, 42, 255])
    let blurred = li.gaussian_blur(card, 1.0)
    let png = li.png_encode(card)
    let qoi = li.qoi_encode(card)
    let jpg = li.jpeg_encode(card, 88)
    let jpg_dec = li.jpeg_decode(jpg, nil)
    print("lumen_image demo OK")
    print("  PNG bytes:  " + str(len(png)))
    print("  QOI bytes:  " + str(len(qoi)))
    print("  JPEG bytes: " + str(len(jpg)) + "  PSNR=" + str(li.psnr(card, jpg_dec)) + "  SSIM=" + str(li.ssim(card, jpg_dec)))
    print("  Sharpness raw=" + str(li.sharpness_score(card)) + " blurred=" + str(li.sharpness_score(blurred)))
    print("  dHash=" + li.dhash(card))
```

Run bundled examples:

```powershell
lumen run examples\demo.lm
lumen run examples\asset_pipeline.lm
lumen run examples\photo_studio.lm
```

## Architecture & Supported Features

| Module | Lines | Features |
| --- | --- | --- |
| `src/core.lm` | 474 | Canonical `4*w*h` RGBA `u8` image representation, hostile-input dimension/pixel/frame/byte bomb guards (`default_limits`, `validate_dims`), creation (`img_new`, `img_blank`, `img_from_rgba/rgb/gray/2d`, `img_to_2d`), linear/radial gradients, checkerboard, noise, `img_from_fn`, `map_pixels`, `replace_color`, HDR float buffers & Reinhard/ACES tone mapping (`img_hdr_new`, `img_tone_map`), `bounding_box`, `img_info`. |
| `src/color.lm` | 523 | `srgb_to_linear`/`linear_to_srgb`, HSV, HSL, CMYK, YCbCr, CIE XYZ, CIELAB, CIELUV, Kelvin `color_temp_rgb`, channel split/merge/extract/swap, mode conversion, premultiply/unpremultiply alpha, `flatten_background`, `set_opacity`, `color_key`, median-cut palette generation, indexed quantization with Floyd-Steinberg dithering. |
| `src/codec_png.lm` | 446 | PNG encoder & decoder (color types 0/2/3/4/6, 8 & 16-bit, `PLTE`+`tRNS`, all 5 filters, Adam7 interlaced decode, `pHYs` DPI, `tEXt`, `eXIf`) + animated PNG (`apng_encode_frames`, `apng_decode_frames`) using stdlib `compress.zlib_*` & `crypto.crc32`. |
| `src/codec_bmp_tga_pnm.lm` | 577 | BMP (24/32-bit), TGA (8/24/32-bit, raw & RLE), PNM (`P1`/`P2`/`P3`/`P4`/`P5`/`P6`/`P7` PAM), QOI (exact lossless RGBA spec), Radiance HDR (RGBE). |
| `src/codec_gif_ico.lm` | 452 | Pure-Lumen GIF LZW + GIF89a static & animated (`gif_encode_frames`, `gif_decode_frames`, Netscape 2.0 loop, disposal), multi-resolution Windows ICO/CUR (with hotspot), Apple ICNS (`icp4`..`ic10`). |
| `src/codec_jpeg.lm` | 599 | Pure-Lumen Baseline JPEG (`SOF0`) encoder & decoder (ITU-T T.81 Annex K standard quantization & Huffman tables, zig-zag, 8×8 FDCT/IDCT, YCbCr↔RGB, `0xFF 0x00` stuffing, JFIF `APP0`, EXIF `APP1`, grayscale + 4:4:4/4:2:2/4:2:0 decode). |
| `src/codec_tiff_misc.lm` | 392 | TIFF (uncompressed & PackBits, `II`/`MM`, multi-page IFD), XBM encode/decode, XPM encode, PCX decode, `detect_format` (20+ magic signatures), pluggable `format_registry_new`/`register_format`. |
| `src/transform.lm` | 412 | Resampling (`nearest`, `bilinear`, `bicubic`, `lanczos`, `box`, `hamming`, `resize_custom`), `resize_percent`, `scale_integer`, `thumbnail`, `resize_fit`, `resize_fill`, `crop`, `auto_crop`, `pad`, `flip_h`/`flip_v`, `rotate_90`/`180`/`270`, `transpose`, `translate`, arbitrary-angle `rotate`, `affine_transform`, `shear`, `perspective_transform`, `polar_warp`. |
| `src/enhance_filters.lm` | 739 | Brightness, contrast, saturation, hue shift, exposure, gamma, vibrance, white balance, levels, `curves_lut`, auto contrast, histogram equalization, invert, grayscale, sepia, threshold, adaptive threshold, posterize, solarize; `convolve`, box/Gaussian/motion/median/bilateral blurs, sharpen, unsharp mask, Sobel/Prewitt/Scharr/Laplacian edges, emboss, pixelate, vignette, bloom, chromatic aberration, film grain, `apply_masked`; image arithmetic & bitwise ops; morphology (`erode`, `dilate`, `open`, `close`, `gradient`) & `distance_transform`. |
| `src/draw.lm` | 286 | Alpha-blended pixels, anti-aliased & thick lines, dashed lines, polylines, rectangles, rounded rectangles, circles, ellipses, arcs, pie slices, polygons, triangles, stars, quadratic & cubic Bézier curves, flood fill. |
| `src/text.lm` | 160 | Built-in crisp 5×7 bitmap ASCII font renderer, `wrap_text`, `measure_text`, `draw_text_ex`/`draw_text` (scale, alignment, spacing, outline, drop shadow), and pluggable `font_provider_new` hook. |
| `src/svg_render.lm` | 289 | SVG parser & rasterizer with XXE/DTD rejection (`viewBox`, `<rect>`, `<circle>`, `<ellipse>`, `<line>`, `<polyline>`, `<polygon>`, `<path>` M/L/H/V/Q/C/Z, `<text>`, named/hex/rgb colors, fill, stroke, opacity). |
| `src/composite.lm` | 411 | All 18 standard blend modes (`normal`, `multiply`, `screen`, `overlay`, `darken`, `lighten`, `color_dodge`, `color_burn`, `hard_light`, `soft_light`, `difference`, `exclusion`, `add`, `subtract`, `hue`, `saturation`, `color`, `luminosity`) + `composite_custom`, `paste`, alpha masking/inversion/feathering, layer stacks, text & image watermarks, horizontal/vertical stitching, collages, sprite sheet pack/split, and shelf-packing texture atlas (`pack_atlas`). |
| `src/metadata.lm` | 273 | Binary EXIF IFD reader/writer (TIFF header, Make/Model/Orientation/Software/DateTime/Artist/Copyright/Description/GPS detection), XMP packet builder/parser (with DTD/XXE guard), `auto_orient` (all 8 orientations), `meta_get`/`set`/`copy`/`strip`/`strip_gps`. |
| `src/analysis.lm` | 302 | Per-channel histograms, min/max/mean/variance/stdev stats, `unique_color_count`, `dominant_colors`, `image_entropy`, Laplacian `sharpness_score`, `images_equal`, `diff_image`, MSE, PSNR, SSIM, perceptual `ahash`/`dhash` & `hamming_distance_hex`. |
| `src/anim_batch.lm` | 288 | Animation timeline editing (`anim_new`, add/insert/remove/resize/crop/map/dedupe/total_duration/sprite-sheet conversion), unified `decode_bytes`/`encode_bytes`/`open_file`/`save_file`/`open_url`/`convert_file`, `generate_favicon_ico`, portable `batch_process`, and native OS-thread `batch_process_parallel` (2-arg `thread.spawn`). |
| `src/lib.lm` | 299 | Unified public API facade re-exporting all 16 submodules. |

## Performance (Native LLVM, 128×128 RGBA)

Measured on Windows with `lumen build --backend llvm` (`Lumen 0.90.0`), timed via `datetime.monotonic_ns()` against a 128×128 gradient + circle test image (pure Lumen, single-threaded except `batch_process_parallel`):

| Operation | Time | Output |
| --- | --- | --- |
| PNG encode | `5.98 ms` | `4,400 B` |
| PNG decode | `21.77 ms` | exact lossless |
| QOI encode | `12.00 ms` | `21,669 B` |
| QOI decode | `12.47 ms` | exact lossless |
| JPEG encode (`q=85`) | `137.60 ms` | `2,932 B` |
| JPEG decode | `250.83 ms` | `PSNR = 40.53 dB` |
| Gaussian blur (`sigma=1.5`) | `131.69 ms` | `128×128 RGBA` |
| Lanczos resize (`128→64`) | `118.09 ms` | `64×64 RGBA` |
| `batch_process_parallel` (4× `64×64`) | Verified | 4 native OS threads (`encode_png` + `resize_half`) |

Note: No reference C/Python library was benchmarked side-by-side; pure-Lumen codecs run ~10–100× slower than SIMD-tuned C libraries (`libjpeg-turbo`, `libpng`, `libvips`) because Lumen 0.90.0 operates on boxed dynamic lists without typed byte arrays or SIMD intrinsics.

## Verification

```powershell
lumen pkg check .
lumen test --all-backends    # 3 test files passed across interp, vm, llvm, asm (48.39s)
lumen run examples\demo.lm
lumen run examples\asset_pipeline.lm
lumen run examples\photo_studio.lm
```

## Not supported

Per Lumen's design principle of keeping the core language minimal so developers build specialized ecosystem packages rather than hardcoding heavy formats into the compiler, the following are **not** built into pure-Lumen `lumen_image`:

- **Heavy/patent-encumbered/modern C codecs:** WebP, AVIF, HEIF/HEIC, JPEG XL, JPEG 2000, OpenEXR, DDS, Photoshop PSD layer trees, Camera RAW / DNG, animated WebP/AVIF, progressive/CMYK JPEG, and compressed TIFF (LZW/JPEG/Deflate). Use `format_registry_new()` + `register_format()` to plug in external FFI or ecosystem codecs cleanly.
- **Full SVG & vector engines:** SVGZ (gzipped SVG), CSS stylesheets, `<linearGradient>`/`<radialGradient>`, clip paths, `<filter>`, transforms, and text-on-path.
- **Complex typography & shaping:** TrueType/OpenType outline parsing, kerning tables, ligatures, RTL/BiDi, HarfBuzz shaping, and OS system font discovery. Pass external renderers via `font_provider_new()`. (See the companion `stb_truetype` package for pure-Lumen TTF rasterization.)
- **Color management & metadata:** Full ICC profile CMM transforms and IPTC binary writing.
- **Hardware acceleration & low-level memory:** SIMD intrinsics, GPU shaders, memory-mapped I/O, zero-copy planar buffers, and out-of-core tiled streaming.
- **HTTP transport:** `open_url` takes a caller-supplied `fetcher_fn(url) -> bytes` hook (e.g., backed by `lumen_requests`).
- **Interpreter/VM multithreading:** `batch_process_parallel` uses `thread.spawn` and runs on native LLVM/ASM backends only; use `batch_process` for portable execution across all backends.

## License

MIT — see [LICENSE](LICENSE).
