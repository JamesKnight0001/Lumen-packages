# qrcode

Pure Lumen QR Code Model 2 generator ported from [nayuki/QR-Code-generator](https://github.com/nayuki/QR-Code-generator) (MIT, commit `9a217d443937f60cc56c1458c39a211d7f2d3af5`).

## Install

```sh
lumen add qrcode
```

## Example

```lumen
import qrcode

fn main():
    let qr = qrcode.encode_text("https://lumen.dev", qrcode.ECC_MEDIUM)
    print(f"version={qrcode.get_version(qr)} size={qrcode.get_size(qr)} mask={qrcode.get_mask(qr)} fnv={qrcode.fnv1a(qr)}")
    print(qrcode.to_ascii(qr, 1))
```

## Supported features

- All 40 QR Code Model 2 versions (`1..40`, `21×21` up to `177×177`).
- All 4 error correction levels (`ECC_LOW`, `ECC_MEDIUM`, `ECC_QUARTILE`, `ECC_HIGH`) with optional automatic ECC boosting.
- Segment modes: numeric (`make_numeric`), alphanumeric (`make_alphanumeric`), byte (`make_bytes`), ECI (`make_eci`), and automatic mode selection (`make_segments`).
- GF(256) Reed-Solomon error correction and block interleaving.
- Automatic optimal mask selection (`0..7`) using exact Nayuki N1–N4 penalty rules (including accurate finder-like N3 pattern detection).
- Output helpers: `get_module`, `get_size`, `get_version`, `get_mask`, `to_ascii`, `to_svg`, and `fnv1a`.
- Hostile input guards: validates version range (`1..40`), mask (`-1..7`), ECC level (`0..3`), byte bounds (`0..255`), numeric/alphanumeric character sets, ECI range (`0..999999`), and input length cap (`4096` bytes).

## Not supported

- Kanji segment mode and dynamic optimal mixed-mode segment switching (`make_segments` picks one mode for the whole string).
- Micro QR codes / QR code decoding (scanning).
- Direct PNG/BMP raster export (compose with a bitmap encoder or render via `to_svg`).

## Verification & upstream ground truth

All 8 module matrix FNV-1a checksums, versions, sizes, and selected masks in `tests/qrcode_test.lm` (`"Hello, world!"`, `"https://lumen.dev"`, numeric, alphanumeric, empty string, 200-byte v8, fixed v1-L mask=0, and 49-byte v4 GitHub URL) matched upstream `nayuki/QR-Code-generator` (`python/qrcodegen.py`, commit `9a217d443937f60cc56c1458c39a211d7f2d3af5`) bit-for-bit.

## Performance

Encoding `"https://github.com/JamesKnight0001/Lumen-packages"` (`ECC_MEDIUM`, version 4, `33×33`, `mask=2`, `fnv=2832039294`), repeated 20 times:

| Implementation | Time (20 runs) | Relative |
| --- | --- | --- |
| Nayuki `qrcodegen.py` (Python 3.11) | 691.134 ms | 1.00x |
| Lumen `qrcode` (native LLVM, 0.90.0) | 693 ms | 1.00x |
| Lumen `qrcode` (bytecode VM, 0.90.0) | 1189 ms | 1.72x slower |
