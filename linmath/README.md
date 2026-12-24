# linmath

Pure Lumen 2D/3D linear algebra library ported from [cglm](https://github.com/recp/cglm) `v0.9.7` (MIT License, commit `888aca08d5bdf38e873ec23d6cac42d7f23a669c`).

## Install

```sh
lumen add linmath
```

## Example

```lumen
import linmath as lm

fn main():
    let proj = lm.perspective(lm.rad(60.0), 16.0 / 9.0, 0.1, 100.0)
    let view = lm.lookat(lm.vec3(0.0, 2.0, 5.0), lm.vec3(0.0, 0.0, 0.0), lm.vec3(0.0, 1.0, 0.0))
    let q = lm.quat_from_axis_angle(lm.rad(45.0), lm.vec3(0.0, 1.0, 0.0))
    let model = lm.mat4_scale(lm.mat4_mul(lm.mat4_translate(lm.mat4_identity(), lm.vec3(1.0, 2.0, 3.0)), lm.quat_to_mat4(q)), lm.vec3(2.0, 3.0, 4.0))
    let pv = lm.mat4_mul(proj, view)
    let mvp = lm.mat4_mul(pv, model)
    let screen = lm.project(lm.vec3(1.0, 0.5, -1.0), pv, lm.vec4(0.0, 0.0, 800.0, 600.0))
    print(f"mvp_w = {lm.mat4_mulv(mvp, lm.vec4(0.5, -0.5, 1.0, 1.0))[3]:.4f}")
    print(f"screen = ({screen[0]:.2f}, {screen[1]:.2f}, {screen[2]:.4f})")
    let q2 = lm.quat_from_axis_angle(lm.rad(90.0), lm.vec3(1.0, 0.0, 0.0))
    let qs = lm.quat_slerp(q, q2, 0.5)
    print(f"slerp = ({qs[0]:.4f}, {qs[1]:.4f}, {qs[2]:.4f}, {qs[3]:.4f})")
```

## Supported features

- Vectors: `vec2`, `vec3`, `vec4` (`zero`, `one`, `add`, `sub`, `mul`, `scale`, `neg`, `dot`, `cross`, `norm2`, `norm`, `distance`, `normalize`, `lerp`, `min`, `max`, `clamp`, `vec2_rotate`, `vec3_reflect`, `vec3_proj`, `vec3_angle`).
- Column-major matrices: `mat3` and `mat4` (`identity`, `zero`, `mul`, `mulv`, `mulv3`, `transpose`, `pick3`, `det`, `inv`, `translate`, `scale`, `rotate`, `rotate_x`, `rotate_y`, `rotate_z`).
- Camera & clipspace projections: `perspective`, `perspective_rh_zo`, `ortho`, `ortho_rh_zo`, `lookat`, `project`, `unproject`, `frustum_planes`.
- Quaternions (`versor` `[x, y, z, w]`): `quat`, `quat_identity`, `quat_from_axis_angle`, `quat_from_euler_xyz`, `quat_mul`, `quat_conj`, `quat_dot`, `quat_norm`, `quat_normalize`, `quat_inv`, `quat_rotate_vec3`, `quat_nlerp`, `quat_slerp`, `quat_to_mat3`, `quat_to_mat4`, `mat4_to_quat`.
- Scalar & geometry helpers: `rad`, `deg`, `clamp`, `lerp`, `smoothstep`, `aabb_merge`, `aabb_intersects`, `ray_intersects_aabb`.
- Error checks: validates vector/matrix lengths, rejects singular `mat3_inv`/`mat4_inv` (`|det| < 1e-12`), zero-norm `quat_inv`, degenerate `perspective`/`ortho`/`lookat` inputs, and equal `smoothstep` edges.

## Not supported

- SIMD intrinsics (SSE/AVX/NEON) and `float32` unboxed stack arrays (values are Lumen `f64` lists).
- Left-handed (`_lh`) projection/lookat variants.
- Non-square matrices (`mat2`, `mat2x3`, `mat3x4`, etc.).
- Bezier/Hermite/Catmull-Rom splines, sphere/capsule/OBB collision helpers, and matrix decomposition (`glm_decompose`).

## Verification & upstream ground truth

All expected values in `tests/linmath_test.lm` were generated directly by compiling and running **cglm `v0.9.7`** (`888aca08d5bdf38e873ec23d6cac42d7f23a669c`) with `clang -O2`. Tests compare `f64` Lumen outputs against `f32` `cglm` outputs within `1e-4`.

## Performance

50,000 iterations of `mat4_mul` + `quat_slerp` + `mat4_mulv`:

| Implementation | Time (50k iters) | Notes |
| --- | --- | --- |
| `cglm v0.9.7` (C, `clang -O2`, `QueryPerformanceCounter`) | 0.105 ms | Stack `float[16]`, inlined; loop-invariant math hoisted by `-O2` |
| Lumen `linmath` (native LLVM, 0.90.0) | 161 ms | Managed `f64` heap-allocated lists per call |
| Lumen `linmath` (bytecode VM, 0.90.0) | 568 ms | Managed `f64` heap-allocated lists per call |
