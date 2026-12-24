# box2d

Pure Lumen 2D rigid-body physics engine ported from [erincatto/box2d-lite](https://github.com/erincatto/box2d-lite) (MIT, commit `227b71b6974ea57ab7e96d40f6374287bd6a0e77`).

## Install

```sh
lumen add box2d
```

## Example

```lumen
import box2d

fn main():
    let w = box2d.create_world(0.0, -10.0, 10)
    let floor = box2d.create_body(100.0, 20.0, box2d.STATIC_MASS)
    floor["position"] = box2d.vec2(0.0, -10.0)
    box2d.add_body(w, floor)

    let box = box2d.create_body(1.0, 1.0, 1.0)
    box["position"] = box2d.vec2(0.0, 4.0)
    box2d.add_body(w, box)

    for _ in 0..120:
        box2d.step_world(w, 1.0 / 60.0)
    print(f"pos=({box['position']['x']}, {box['position']['y']}) rot={box['rotation']} arbiters={len(w['arbiters'])}")
```

## Supported features

- Oriented 2D box rigid bodies (`create_body`, mass, moment of inertia `m*(w²+h²)/12`, static bodies via `STATIC_MASS`, friction, forces, torques).
- Exact Box2D Lite SAT + Sutherland-Hodgman incident-edge clipping box-box contact manifold (`collide_boxes`).
- Sequential impulse solver with contact feature caching, warm starting (`warm_starting`), accumulated impulses (`accumulate_impulses`), Baumgarte position correction (`position_correction`), and Coulomb friction clamping.
- Revolute pin joints (`create_joint`) with softness and bias factor.
- World management (`create_world`, `add_body`, `add_joint`, `clear_world`, `step_world`).
- Hostile input guards: rejects non-positive/non-finite dimensions, negative mass, non-finite gravity, out-of-range iterations (`1..1000`), invalid `dt` (`<0`, `>1`, NaN/Inf), max bodies (`1024`), max joints (`1024`), and singular joint mass matrices.

## Not supported

- Full Box2D v2/v3 shapes (circles, capsules, arbitrary convex polygons, chains, edges).
- Dynamic tree / sweep-and-prune broad-phase (uses O(n²) broad-phase matching Box2D Lite).
- Continuous collision detection (CCD / bullets), sleeping islands, restitution/bounce, collision filtering categories/masks, ray casts, AABB queries, sensors.
- Prismatic, distance, weld, wheel, motor, and gear joints (only revolute joint is included).

## Verification & upstream ground truth

All falling-box (`DROP`), friction slide (`SLIDE`), revolute pendulum (`PENDULUM`), and 5-box vertical stack (`STACK`) positions, angles, velocities, and arbiter counts in `tests/box2d_test.lm` were verified against compiled upstream `erincatto/box2d-lite` (`227b71b6974ea57ab7e96d40f6374287bd6a0e77`).

## Performance

5-box vertical stack on a static floor, `200` simulation steps (`dt = 1/60`, `10` solver iterations), repeated `10` times:

| Implementation | Time (10 × 200 steps) | Relative |
| --- | --- | --- |
| `box2d-lite` (C++, `clang++ -O2`) | 17.167 ms | 1.00x |
| Lumen `box2d` (native LLVM, 0.90.0) | 5204 ms | 303.1x slower |
| Lumen `box2d` (bytecode VM, 0.90.0) | 13689 ms | 797.4x slower |
