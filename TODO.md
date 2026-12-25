# Lumen Package Roadmap & Priority TODO

Cross-checked against the **27 existing packages** in `Z\packages` and **Lumen 0.90.0 stdlib** (so we never duplicate what already exists).

> **Keep core minimal:** Everything below belongs in composable ecosystem packages, not hardcoded into Lumen.

---

## Already Covered (Skip Rebuilding)

- **In Lumen 0.90.0 stdlib:** `tensor` (2D + N-D **autograd**), `simd` (AVX2+FMA), `gpu` (CUDA), `crypto` (SHA-256/512, BLAKE3, HMAC, HKDF, PBKDF2, Argon2id, AES-GCM, ChaCha20-Poly1305, X25519, Ed25519), `regex` (Thompson NFA), `sqlite`, `json`, `encoding` (CSV/TOML/YAML/XML/MsgPack), `compress` (deflate/gzip/zlib/tar/zip/zstd stored-only), `datetime`, `log`, `cli`, `uuid`, `url`, `ws`, `bigint`, `decimal`, `set`, `deque`, `heap`, `proc`, `fs`, `path`, `bits`, `bytes`.
- **In `Z\packages` (27):**
  - [x] `strutil`, `testkit`, `url`, `csv`
  - [x] `yaml`, `jinja`, `markdown`, `msgpack`
  - [x] `linmath`, `stb_image`, `stb_rect_pack`, `stb_truetype`
  - [x] `imgui`, `cgltf`, `box2d`
  - [x] `qrcode`, `redis`, `postgres`, `tiktoken`
  - [x] `lumen_web`, `lumen_requests`, `lumen_image`, `lumen_plot`, `lumen_view`
  - [x] `lumen_numpy` (`v0.2.0` — local commit `fd3a431`)
  - [x] `lumen_dataframe` (`v0.1.0` — local commit `aa568db`)
  - [x] `lumen_terminal` (`v0.1.0` — Rich + Textual-caliber terminal & TUI library)

---

## Priority 0 — Core Ecosystem Foundations

1. [x] **`lumen_numpy`** *(v0.2.0 done — local commit `fd3a431`)*
   - **Reference:** NumPy (BSD-3-Clause)
   - **Scope:** Rich N-D array API, broadcasting, slicing/fancy indexing, masks, linear algebra wrappers, FFT, RNG distributions, and `einsum` built on stdlib `tensor` + `simd` + `linmath`.
   - **Unlocks:** `lumen_dataframe`, `lumen_science`, `lumen_ml`, `lumen_nn`, `lumen_vision`, and faster `lumen_plot` / `lumen_image`.

2. [x] **`lumen_dataframe`** *(v0.1.0 done — local commit `aa568db`)*
   - **Reference:** Pandas / Polars (BSD-3-Clause / MIT)
   - **Scope:** Columnar `Series` & `DataFrame`, filtering, `groupby`/aggregations, joins/merges, pivots, rolling windows, missing values, CSV/JSON/SQLite/Apache Parquet I/O, and `lumen_plot` integration.

3. [ ] **`lumen_science`**
   - **Reference:** SciPy (BSD-3-Clause)
   - **Scope:** Numerical integration, root finding, curve fitting, spline/RBF interpolation, optimization (Nelder-Mead, BFGS, simplex), ODE/PDE solvers, signal filtering/FFT windows, and special functions (reusing/generalizing math inside `lumen_plot`).

4. [ ] **`lumen_db`**
   - **Reference:** SQLAlchemy (MIT)
   - **Scope:** Unified query builder, parameterized execution, simple schema/migration runner, and row mapping over stdlib `sqlite`, `postgres`, and `redis`.

---

## Priority 1 — AI, Documents & Developer Experience

5. [ ] **`lumen_ml`**
   - **Reference:** Scikit-learn (BSD-3-Clause)
   - **Scope:** Linear/logistic/ridge/lasso regression, KNN, k-means, decision trees, random forest, SVM, PCA, pipelines, train/test split, and cross-validation metrics (on top of `lumen_numpy`).

6. [ ] **`lumen_nn`**
   - **Reference:** PyTorch / Keras (BSD-3-Clause / Apache-2.0)
   - **Scope:** Ergonomic `Layer`/`Sequential`/`Module` abstractions, `SGD`/`Adam`/`AdamW`, losses, LR schedulers, DataLoader, and weight serialization wrapping stdlib `tensor` autograd.

7. [ ] **`lumen_pdf`**
   - **Reference:** pypdf / ReportLab (BSD-3-Clause)
   - **Scope:** Full PDF 1.4/1.7 writer, multi-page layout/tables/images, merge/split/rotate, and basic text/metadata extraction (superseding `lumen_plot`'s minimal PDF export).

8. [ ] **`lumen_xlsx`**
   - **Reference:** openpyxl (MIT)
   - **Scope:** Excel `.xlsx` read/write, sheets, formulas, cell formatting, and numeric/date types built on stdlib ZIP (`compress`) + XML.

9. [x] **`lumen_terminal`** *(v0.1.0 done)*
   - **Reference:** Rich / Textual (MIT)
   - **Scope:** ANSI truecolor styling, tables, trees, panels, syntax highlighting, progress bars, spinners, and interactive TUI primitives.

10. [ ] **`lumen_validate`**
    - **Reference:** Pydantic (MIT)
    - **Scope:** Declarative schema validation, type coercion, nested objects, detailed error paths, and JSON Schema export (plugs directly into `lumen_web` & `lumen_requests`).

---

## Priority 2 — Graphics, Vision, Games & Audio

11. [ ] **`tinyrenderer`** *(previously queued #1)*
    - **License:** MIT / zlib
    - **Scope:** 3D software rasterizer (z-buffer, perspective-correct UV, Phong/PBR shading, shadow maps) + optional dynamic `cffi` OpenGL backend composing `linmath`, `cgltf`, `stb_image`, `imgui`, and `lumen_view`.

12. [ ] **`lumen_vector`** *(previously queued #2)*
    - **Reference:** `plutovg` / `nanovg` (MIT)
    - **Scope:** Crisp anti-aliased 2D vector paths, cubic Béziers, gradients, dashed strokes, and Porter-Duff compositing (upgrades `lumen_image`, `lumen_plot`, and `imgui`).

13. [ ] **`fastnoiselite` + `earcut`** *(previously queued #3; `stb_image_write` already covered by `lumen_image`)*
    - **Licenses:** MIT (`fastnoiselite`), ISC (`earcut`)
    - **Scope:** Perlin/Simplex/Cellular/Voronoi/domain-warped noise + Mapbox polygon triangulation for concave polygons & holes.

14. [ ] **`lumen_vision`**
    - **Reference:** OpenCV (Apache-2.0)
    - **Scope:** Canny/Harris/ORB features, Hough lines/circles, connected components, contours, template matching, optical flow, and calibration on top of `lumen_image` + `lumen_numpy`.

15. [ ] **`lumen_audio`**
    - **Reference:** `miniaudio` (MIT-0 / Public Domain)
    - **Scope:** WAV/FLAC/OGG decode, resampling, biquad/FIR filters, FFT/spectrograms, and optional dynamic `cffi` playback (WASAPI/WinMM on Windows).

---

## Priority 3 — Symbolic, Algorithms & Extra Utilities

16. [ ] **`lumen_symbolic`**
    - **Reference:** SymPy (BSD-3-Clause)
    - **Scope:** Expression AST algebra (simplify, expand, factor, symbolic differentiation/integration, equation solving, LaTeX output) feeding directly into `lumen_plot`.

17. [ ] **`lumen_graph`**
    - **Reference:** NetworkX (BSD-3-Clause)
    - **Scope:** Directed/weighted graphs, BFS/DFS, Dijkstra, A*, topological sort, SCC, MST, PageRank, and shortest paths.

18. [ ] **`lumen_search`**
    - **Reference:** Tantivy (MIT)
    - **Scope:** Inverted index, BM25 ranking, tokenization/stemming, phrase & prefix search, and disk persistence.

19. [ ] **`lumen_fuzzy`**
    - **Reference:** RapidFuzz (MIT)
    - **Scope:** Levenshtein, Damerau-Levenshtein, Jaro-Winkler, and token-sort/set fuzzy matching.

20. [ ] **`lumen_system` & `lumen_automation`**
    - **Reference:** `sysinfo` / `psutil` / `PyAutoGUI` (MIT / BSD-3-Clause)
    - **Scope:** CPU/RAM/disk/process stats, OS clipboard, window queries, and mouse/keyboard automation via dynamic `cffi` backends.

---

## Deferred / Better After Compiler FFI & Hardware Fixes

These depend heavily on C ABI callbacks, submodule `extern "C"` DLL linking, zero-copy typed buffers, or external native runtimes (`investigations/2026-12-24-graphics-gui-and-hardware-access-limits.md`):

- [ ] **`lumen_window`** (cross-platform GLFW/SDL wrapper — waits on Windows `cffi.callback` gate + submodule `extern "C"` linking)
- [ ] **`lumen_graphics`** (Vulkan/Direct3D/WebGPU wrapper — waits on zero-copy buffers + `extern "C"` linking)
- [ ] **`lumen_video`** (FFmpeg wrapper), **`lumen_llm`** (`llama.cpp` wrapper), **`lumen_inference`** (ONNX Runtime wrapper), **`lumen_speech`** (`whisper.cpp` wrapper)
- [ ] **`lumen_browser`** (Playwright/CDP automation driver — plugs into `lumen_requests`'s `browser_provider_new`)
- [ ] **`lumen_tls`** (OpenSSL/SChannel wrapper — unlocks HTTPS server, `wss://`, HTTP/2, and TLS for `redis`/`postgres`)
- [ ] **`lumen_docx` / `lumen_pptx`**, **`lumen_ssh` / `lumen_email` / `lumen_mqtt` / `lumen_grpc`**, **`lumen_usb` / `lumen_bluetooth` / `lumen_serial`**, **`lumen_git` (`libgit2`)**, **`lumen_ocr` (`Tesseract`)**
