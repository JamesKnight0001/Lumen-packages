# cgltf

Pure Lumen glTF 2.0 and GLB binary parser, validator, buffer/accessor reader, and node transform evaluator ported from [jkuhlmann/cgltf](https://github.com/jkuhlmann/cgltf) `v1.15` (MIT, commit `360db1a95480fe102ae9c69b27c5d101167ff5ba`).

## Install

```sh
lumen add cgltf
```

## Example

```lumen
import cgltf

fn main():
    let gltf_json = "{\"asset\":{\"version\":\"2.0\",\"generator\":\"lumen-test\"},\"buffers\":[{\"byteLength\":42,\"uri\":\"data:application/octet-stream;base64,AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAAAAABAAIA\"}],\"bufferViews\":[{\"buffer\":0,\"byteOffset\":0,\"byteLength\":36},{\"buffer\":0,\"byteOffset\":36,\"byteLength\":6}],\"accessors\":[{\"bufferView\":0,\"componentType\":5126,\"count\":3,\"type\":\"VEC3\"},{\"bufferView\":1,\"componentType\":5123,\"count\":3,\"type\":\"SCALAR\"}],\"meshes\":[{\"primitives\":[{\"attributes\":{\"POSITION\":0},\"indices\":1}]}],\"nodes\":[{\"mesh\":0,\"translation\":[1,2,3]}]}"
    let data = cgltf.parse_json(gltf_json)
    cgltf.load_buffers(data)
    cgltf.validate(data)
    let pos = cgltf.accessor_unpack_floats(data, 0)
    let idx = cgltf.accessor_unpack_indices(data, 1)
    let wm = cgltf.node_transform_world(data, 0)
    print(f"version={data['asset']['version']} verts={len(pos)/3} indices={idx} tx={wm[12]} ty={wm[13]} tz={wm[14]}")
```

## Supported features

- `parse` (auto-detects GLB v2 binary container vs glTF 2.0 JSON), `parse_json`.
- `load_buffers` (attaches GLB `BIN` chunk and decodes `data:...;base64,...` buffer URIs via strict RFC 4648 `load_buffer_base64`).
- `decode_uri` (percent-decoding matching `cgltf_decode_uri`).
- `validate` (checks glTF version `2.x`, buffer/bufferView/accessor/primitive index & byte bounds, node cycle detection with depth cap `256`).
- Accessors: `num_components`, `component_size`, `calc_size`, `accessor_read_float`, `accessor_read_uint`, `accessor_read_index`, `accessor_unpack_floats`, `accessor_unpack_indices`.
- Component types: `BYTE` (5120), `UNSIGNED_BYTE` (5121), `SHORT` (5122), `UNSIGNED_SHORT` (5123), `UNSIGNED_INT` (5125), `FLOAT` (5126), normalized integers, `byteStride`, `MAT2` 1-byte column padding, and sparse accessor overrides.
- Node transforms: `node_transform_local` and `node_transform_world` (4×4 column-major matrix from either `matrix` or TRS `translation`/`rotation`/`scale`, exact formula from `cgltf.h`).
- Hostile input guards: rejects empty input, invalid GLB magic/version, truncated chunks, invalid JSON/base64, oversized base64 buffers (>64 MiB), out-of-bounds views/accessors/nodes, and cyclic node graphs.

## Not supported

- External `.bin` file I/O (`cgltf_parse_file` / loading relative URI files from disk).
- `cgltf_write.h` serialization.
- glTF extensions (`KHR_draco_mesh_compression`, `EXT_meshopt_compression`, `KHR_lights_punctual`, `KHR_texture_transform`, `KHR_materials_*`).
- `MAT3` 1-byte/2-byte column-padded matrix unpacking (size calculation `calc_size` is supported).

## Verification & upstream ground truth

All accessor values, sparse overrides, normalized `UNSIGNED_BYTE` colors, parent/child TRS world matrices, `calc_size` matrix padding sizes, and `decode_uri` output in `tests/cgltf_test.lm` were verified against compiled upstream `cgltf.h v1.15` (`360db1a95480fe102ae9c69b27c5d101167ff5ba`).

## Performance

Parsing, loading buffers, and unpacking a 1,000-vertex / 3,000-index GLB (`18,420` bytes), repeated 20 times (`isum=29970000`):

| Implementation | Time (20 runs) | Vertex sum | Relative |
| --- | --- | --- | --- |
| `cgltf.h v1.15` (C++, `clang++ -O2`) | 0.473 ms | `1058939.88` (f32) | 1.00x |
| Lumen `cgltf` (native LLVM, 0.90.0) | 551 ms | `1058940.00` (f64) | 1165x slower |
| Lumen `cgltf` (bytecode VM, 0.90.0) | 1520 ms | `1058940.00` (f64) | 3214x slower |
