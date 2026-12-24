# msgpack

Pure Lumen MessagePack binary serializer and deserializer ported from [msgpack-python](https://github.com/msgpack/msgpack-python) `v1.2.4` (Apache-2.0, commit `a284599c6e2ddb71459f3457a846022d3774ac30`).

## Install

```sh
lumen add msgpack
```

## Example

```lumen
import msgpack
import bytes

fn main():
    let payload = {
        "name": "Lumen",
        "ver": 90,
        "pi": 3.141592653589793,
        "ok": true,
        "empty": nil,
        "tags": ["fast", "small"],
        "blob": msgpack.bin(bytes.from_hex("010203")),
        "ts": msgpack.ext(-1, bytes.from_hex("6553f100")),
    }
    let hex = msgpack.pack_hex(payload)
    print("packed hex:", hex)
    let out = msgpack.unpack_hex(hex)
    print(out["name"], out["ver"], out["ok"], len(out["blob"]), out["ts"]["code"])
```

## Supported features

- Public API: `msgpack.packb` / `msgpack.pack`, `msgpack.unpackb` / `msgpack.unpack`, `msgpack.unpack_all`, `msgpack.pack_hex`, `msgpack.unpack_hex`, `msgpack.bin`, `msgpack.is_bin`, `msgpack.ext`, `msgpack.is_ext`.
- Encodes canonical minimal MessagePack representations for:
  - `nil` (`0xc0`), `bool` (`0xc2`/`0xc3`).
  - `i64`: positive fixint (`0..127`), negative fixint (`-32..-1`), `uint8`/`uint16`/`uint32`/`uint64` (up to `i64` max), `int8`/`int16`/`int32`/`int64`.
  - `f64` (`0xcb` big-endian IEEE-754, including `inf`, `-inf`, `nan`).
  - `str` (`fixstr`/`str8`/`str16`/`str32`, UTF-8).
  - Binary payloads via `msgpack.bin(bytes)` (`bin8`/`bin16`/`bin32`).
  - `list` (`fixarray`/`array16`/`array32`) and `map` (`fixmap`/`map16`/`map32`).
  - `ExtType` via `msgpack.ext(code, data)` (`fixext1/2/4/8/16`, `ext8/16/32`, `code` in `-128..=127`).
- Decodes all format families above plus `float32` (`0xca`) and multi-object streams (`unpack_all`).
- Note on Lumen `bytes`: Lumen represents `bytes` values as `list` of `i64` byte values (`0..255`), so `msgpack.bin(...)` distinguishes binary blobs from MessagePack arrays when packing.
- Hostile input guards: rejects empty input in `unpackb`, trailing garbage bytes, reserved `0xc1` format byte, truncated reads, untrusted `array`/`map`/`str`/`bin` length prefixes exceeding remaining bytes (no bomb allocation), `uint64 > i64` max, non-scalar map keys, nesting depth > `128`, and decoded node count > `200,000`.

## Not supported

- Unsigned 64-bit integers greater than `9223372036854775807` (`2^63 - 1`) — raises an overflow error on unpack.
- Native `Timestamp` datetime conversion — `ext` code `-1` is returned as `{"__msgpack_ext__": true, "code": -1, "data": ...}`.
- `use_single_float` packer option (`float` always packs as IEEE-754 `float64`).
- Custom `default`, `ext_hook`, or `object_hook` callbacks.
- Non-scalar mapping keys (`list` / `map` keys).

## Verification & upstream ground truth

All 47 expected hex vectors in `tests/msgpack_test.lm` were generated directly from upstream **msgpack-python `v1.2.4`** (`msgpack.fallback`, commit `a284599c6e2ddb71459f3457a846022d3774ac30`).

## Performance

Packing and unpacking a 500-record list of maps (`19,509` encoded bytes) 20 times (after 1 warmup cycle):

| Implementation | Time (20 pack+unpack) | Relative |
| --- | --- | --- |
| `msgpack-python v1.2.4` (`msgpack.fallback`, Python 3.11.0) | 352.30 ms | 1.00x |
| Lumen `msgpack` (native LLVM, 0.90.0) | 300 ms | 1.17x faster |
| Lumen `msgpack` (bytecode VM, 0.90.0) | 597 ms | 1.69x slower |
