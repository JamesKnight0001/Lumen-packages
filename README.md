# Lumen Packages (`Lumen-packages`)

Official starter package registry for [Lumen](https://github.com/JamesKnight0001/Lumen) (`0.81.0+`).

With scoped module namespaces (`pub fn`) and `lumen.toml`, independent packages can share clean function names (`url.parse`, `csv.parse`) with zero global collisions.

## Available Packages

| Package | Version | Description | Install |
| --- | --- | --- | --- |
| `strutil` | `0.1.0` | Lines, words, slugs, truncation, padding, HTML escaping | `lumen add strutil` |
| `testkit` | `0.1.0` | Ergonomic assertions (`eq`, `ne`, `near`, `contains`, `ok`) | `lumen add testkit` |
| `url` | `0.1.0` | URL parser (`url.parse`), builder, query codec, percent encoding | `lumen add url` |
| `csv` | `0.1.0` | RFC 4180 CSV parser (`csv.parse`), record mapper, writer | `lumen add csv` |
| `yaml` | `0.1.0` | Pure Lumen YAML 1.1 parser & emitter ported from PyYAML 6.0.3 | `lumen add yaml` |
| `jinja` | `0.1.0` | Pure Lumen template engine ported from Jinja2 3.1.6 | `lumen add jinja` |
| `markdown` | `0.1.0` | Pure Lumen CommonMark parser & HTML renderer ported from cmark 0.31.2 | `lumen add markdown` |
| `msgpack` | `0.1.0` | Pure Lumen MessagePack serializer ported from msgpack-python v1.2.4 | `lumen add msgpack` |
| `linmath` | `0.1.0` | Pure Lumen 2D/3D linear algebra ported from cglm v0.9.7 | `lumen add linmath` |
| `stb_image` | `0.1.0` | Pure Lumen image decoder (PNG, BMP, TGA, PNM) ported from `stb_image.h` v2.34 | `lumen add stb_image` |
| `stb_rect_pack` | `0.1.0` | Pure Lumen skyline rectangle packer ported from `stb_rect_pack.h` v1.02 | `lumen add stb_rect_pack` |
| `stb_truetype` | `0.1.0` | Pure Lumen TrueType parser & rasterizer ported from `stb_truetype.h` v1.28 | `lumen add stb_truetype` |
| `imgui` | `0.1.0` | Pure Lumen immediate-mode GUI ported from Dear ImGui v1.92.9b (with software BMP/PNG renderer) | `lumen add stb_rect_pack stb_truetype imgui` |
| `cgltf` | `0.1.0` | Pure Lumen glTF 2.0 and GLB binary parser ported from `cgltf.h` v1.15 | `lumen add cgltf` |
| `box2d` | `0.1.0` | Pure Lumen 2D rigid-body physics engine ported from Box2D Lite | `lumen add box2d` |
| `qrcode` | `0.1.0` | Pure Lumen QR Code Model 2 generator (versions 1..40, L/M/Q/H) ported from Nayuki | `lumen add qrcode` |
| `redis` | `0.1.0` | Pure Lumen Redis RESP2/RESP3 protocol and TCP client ported from `redis-py` v7.4.1 | `lumen add redis` |
| `postgres` | `0.1.0` | Pure Lumen PostgreSQL v3.0 wire protocol, MD5/SCRAM-SHA-256 auth, and TCP client ported from `pg8000` | `lumen add postgres` |
| `tiktoken` | `0.1.0` | Pure Lumen BPE tokenizer (`.tiktoken` rank loader, special tokens, pre-tokenization) ported from `tiktoken` 0.9.0 | `lumen add tiktoken` |
| `lumen_web` | `0.2.0` | Pure Lumen web framework (concurrent Keep-Alive & threaded HTTP/1.1 server, router, OpenAPI, middleware, tracing/OTel, Prometheus, SQLite cache/sessions, JWT/OAuth2, templates, VFS/static, LB/proxy, SSE, RFC 6455 WebSockets) | `lumen add lumen_web` |
| `lumen_requests` | `0.1.0` | Pure Lumen HTTP/HTTPS client, sessions, cookies, Digest/OAuth1/OAuth2, HTTP/SOCKS4/SOCKS5 proxies, caching, GraphQL/SOAP/SSE/WS, HTML5/XML DOM, CSS/XPath, extraction, robots.txt crawler, transfers & export | `lumen add lumen_requests` |
| `lumen_image` | `0.1.0` | Pure Lumen image processing (PNG/APNG, JPEG, GIF89a, BMP, TGA, PNM/PAM, QOI, HDR, ICO/CUR/ICNS, TIFF, XBM/XPM, PCX codecs; color spaces & dithering; resampling & transforms; filters & morphology; 2D drawing, bitmap text & SVG; 18 blend modes & layers; EXIF/XMP; SSIM/PSNR/aHash/dHash; animation & batch) | `lumen add lumen_image` |
| `lumen_plot` | `0.1.0` | Pure Lumen 2D/3D math graphing & scientific visualization (expr parser, calculus/ODE/PDE/vector calc, complex domain coloring, fractals, stats, 3D surfaces & FEM meshes, LaTeX-style math text, real-time ring buffers, GIF/APNG animation, PNG/BMP/SVG/EPS/PGF/PDF/HTML export) | `lumen add lumen_plot` |
| `lumen_view` | `0.1.0` | Interactive desktop window viewer (Win32 + OpenGL3 via Dear ImGui) and headless preview for `lumen_image` and `lumen_plot` (pan/zoom, pixel/data inspectors, gallery mode, Save PNG/SVG/HTML) | `lumen add stb_rect_pack stb_truetype imgui lumen_image lumen_plot lumen_view` |
| `lumen_numpy` | `0.2.0` | Comprehensive pure-Lumen NumPy 2.x-compatible N-D arrays on stdlib `tensor.nd_*` (13 dtypes incl. `bool`/`c128`, strided slicing, setops, bitwise, nan-stats, histograms, interp, `eig`/`svd`/`matrix_exp`/`tensorsolve`, Bluestein complex FFT, polynomials, RNG, ellipsis `einsum`/`tensordot`, `.npy`/`.npz`/text I/O) | `lumen add lumen_numpy` |
| `lumen_dataframe` | `0.1.0` | Professional pure-Lumen columnar `Series` & `DataFrame` modeled after Pandas 2.x and Polars 1.x (10 nullable dtypes, `.str`/`.dt`/`.cat`, `GroupBy`, `over()` windows, rolling/EWM/OHLC, 7 join types + `merge_asof`, pivot/melt/crosstab, expression AST & `LazyFrame` optimizer, CSV/JSON/NDJSON/SQLite/MsgPack/Apache Parquet I/O, HTML/Markdown/LaTeX/plot bridge) | `lumen add lumen_dataframe` |
| `lumen_terminal` | `0.1.0` | Rich/Textual-caliber terminal styling, ANSI truecolor/256/16 + WCAG contrast, Rich markup, Unicode CJK cell-width surgery, 16 box styles, tables, trees, sparklines/bars/meters, 12-language syntax highlighting, Markdown renderer, progress/spinners, HTML/SVG export, Windows `kernel32.dll` `cffi` console, and double-buffered TUI primitives | `lumen add lumen_terminal` |

## Search & Install

```powershell
lumen search            # lists packages from index.json
lumen add url csv       # adds to lumen.toml + installs into lumen_modules/ + updates lumen.lock
lumen test              # runs @test suites
```

By default `lumen` resolves bare package names against:

```text
https://raw.githubusercontent.com/JamesKnight0001/Lumen-packages/main
```

Override per-project in `lumen.toml` under `[registry] url = "..."` or via `$env:LUMEN_REGISTRY`.

## Authoring a New Package

```powershell
lumen new --lib mypkg
cd mypkg
lumen pkg check
lumen test --all-backends
```

## Verify Locally

```powershell
.\packages\verify.ps1
```
