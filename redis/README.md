# redis

Pure Lumen Redis RESP2/RESP3 protocol encoder/decoder and TCP client ported from [redis/redis-py](https://github.com/redis/redis-py) `v7.4.1` (MIT, commit `f93955c152f29aaef2a83563dac431dd6633b61d`).

## Install

```sh
lumen add redis
```

## Example

```lumen
import bytes
import redis

fn main():
    let wire = redis.pack_command(["SET", "greeting", "hello world", "EX", 60])
    let parsed = redis.parse_response(bytes.from_str("+OK\r\n"))
    let resp3 = redis.parse_response(bytes.from_str("%2\r\n$4\r\nname\r\n$3\r\nAda\r\n$5\r\nscore\r\n:42\r\n"))
    print(f"wire_hex={bytes.to_hex(wire)}")
    print(f"simple={parsed['value']} map={resp3['value']['name']}:{resp3['value']['score']}")
```

## Supported features

- Full RESP2 & RESP3 wire encoding (`pack_command`, `pack_commands`) and decoding (`parse_response`, `parse_all`): Simple Strings `+`, Errors `-`, Integers `:`, Bulk Strings `$` (`$-1` nil), Arrays `*` (`*-1` nil), RESP3 Null `_`, Booleans `#`, Doubles `,`, Big Numbers `(`, Bulk Errors `!`, Verbatim Strings `=`, Maps `%`, Sets `~`, and Pushes `>`.
- TCP client over Lumen `net` (`connect`, `close`, `execute_command`, `pipeline`) plus `connect_mock(responder)` for deterministic offline testing.
- High-level commands mirroring `redis-py`: `ping`, `echo`, `get`, `set`, `set_ex`, `set_nx`, `delete`, `exists`, `incr`, `decr`, `expire`, `ttl`, `mget`, `mset`, `hset`, `hget`, `hgetall`, `hdel`, `lpush`, `rpush`, `lpop`, `rpop`, `lrange`, `sadd`, `smembers`, `srem`, `zadd`, `zrange`, `publish`, `select`, `auth`.
- Hostile input guards: max nesting depth (`64`), max bulk payload (`64 MiB`), max container items (`100000`), strict CRLF & truncation checks, port range validation (`1..65535`).

## Not supported

- TLS/SSL sockets, Unix domain sockets, connection pooling, async/await client, Redis Sentinel/Cluster routing, and live Pub/Sub listener loops.
- Streaming partial TCP chunk reassembly across multiple `recv` calls (reads up to 64 KiB per round-trip).
- Redis Streams, Geo, HyperLogLog, JSON/Search module commands.

## Verification & upstream ground truth

All command wire hex vectors (`SET`, `HSET`, `MGET`, `PING`) and byte totals (`57,780` bytes for 1,000 `SET` commands) in `tests/redis_test.lm` matched upstream `redis/redis-py v7.4.1` (`f93955c152f29aaef2a83563dac431dd6633b61d`) byte-for-byte.

## Performance

Encoding 1,000 `SET key:i value-i EX 300` commands (`57,780` bytes total):

| Implementation | Time (1,000 cmds) | Relative |
| --- | --- | --- |
| `redis-py v7.4.1` (Python 3.11) | 18.070 ms | 1.00x |
| Lumen `redis` (native LLVM, 0.90.0) | 391 ms | 21.6x slower |
| Lumen `redis` (bytecode VM, 0.90.0) | 659 ms | 36.5x slower |
