# stb_rect_pack

Pure Lumen skyline rectangle packer ported from [nothings/stb](https://github.com/nothings/stb) `stb_rect_pack.h` `v1.02` (MIT / Public Domain, commit `21866938dc8288aec83f31bb02e655a0d3847cd7`).

## Install

```sh
lumen add stb_rect_pack
```

## Example

```lumen
import stb_rect_pack as rp

fn main():
    let ctx = rp.init_target(64, 64, rp.HEURISTIC_BL)
    let rects = [
        rp.rect(0, 12, 18),
        rp.rect(1, 20, 10),
        rp.rect(2, 15, 15),
        rp.rect(3, 30, 8),
        rp.rect(4, 10, 24),
        rp.rect(5, 16, 16),
    ]
    let ok = rp.pack_rects(ctx, rects)
    print("all_packed:", ok, "valid:", rp.verify_packing(64, 64, rects))
    for r in rects:
        print(f"id={r['id']} pos=({r['x']},{r['y']}) size={r['w']}x{r['h']} packed={r['was_packed']}")
```

## Supported features

- Public API: `HEURISTIC_BL`, `HEURISTIC_BF`, `rect(id, w, h)`, `init_target(width, height, heuristic = 0)`, `setup_heuristic(ctx, heuristic)`, `pack_rects(ctx, rects)`, `verify_packing(width, height, rects)`.
- Both upstream Skyline heuristics: Bottom-Left (`HEURISTIC_BL`) and Best-Fit (`HEURISTIC_BF`) with right-edge alignment candidate search.
- Stable height-descending (tie-break width-descending) merge sort, matching upstream placement coordinates exactly.
- Multi-batch incremental packing into an existing target context.
- Partial packing on overflow (returns `false`, sets unpacked rects' `x = y = 2147483647`, `was_packed = false`).
- Zero-width and zero-height rects (`was_packed = true`).
- Hostile input guards: rejects non-positive or `> 65,536` target dimensions, negative rect sizes, invalid heuristics, and `> 100,000` rects.

## Not supported

- `stbrp_setup_allow_out_of_mem` fixed-node-array quantization mode (Lumen grows the skyline dynamically without node exhaustion).
- `stbrp_coord` 16-bit integer coordinate wrapping.

## Verification & upstream ground truth

All expected coordinates in `tests/stb_rect_pack_test.lm` (BL 10-rect atlas, BF 10-rect atlas, overflow case, zero-size rects, and 1,000-rect atlas `max_y = 617`) were verified verbatim against compiled upstream `stb_rect_pack.h v1.02` (`21866938dc8288aec83f31bb02e655a0d3847cd7`).

## Performance

Packing 1,000 glyph-like rectangles into a 1024×1024 atlas (`max_y = 617`), repeated 20 times:

| Implementation | Time (20 runs) | Relative |
| --- | --- | --- |
| `stb_rect_pack.h v1.02` (C, `clang -O2`) | 16.934 ms | 1.00x |
| Lumen `stb_rect_pack` (native LLVM, 0.90.0) | 709 ms | 41.9x slower |
| Lumen `stb_rect_pack` (bytecode VM, 0.90.0) | 1160 ms | 68.5x slower |
