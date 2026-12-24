# postgres

Pure Lumen PostgreSQL v3.0 wire protocol encoder/decoder, authentication helpers (cleartext, MD5, SCRAM-SHA-256), and TCP client ported from [tlocke/pg8000](https://codeberg.org/tlocke/pg8000) (BSD-3-Clause, commit `0431f50d497a2715c1d809998b1d940d25dc0ea8`).

## Install

```sh
lumen add postgres
```

## Example

```lumen
import bytes
import postgres as pg

fn main():
    let startup = pg.startup_message("postgres", "mydb", nil)
    let q = pg.query_message("SELECT 1;")
    let md5_pw = pg.md5_password("postgres", "secret", [0x12, 0x34, 0x56, 0x78])
    print(f"startup={bytes.to_hex(startup)}")
    print(f"query={bytes.to_hex(q)}")
    print(f"md5={md5_pw}")
```

## Supported features

- Frontend wire encoders: `startup_message`, `password_message`, `sasl_initial_response`, `sasl_response`, `query_message`, `parse_message`, `bind_message`, `describe_message`, `execute_message`, `sync_message`, `terminate_message`.
- Backend message parser (`parse_message_at`, `parse_all_messages`): `Authentication` (OK, Cleartext, MD5, SASL), `ParameterStatus`, `BackendKeyData`, `ReadyForQuery`, `RowDescription`, `DataRow`, `CommandComplete`, `ErrorResponse`, `NoticeResponse`, `ParseComplete`, `BindComplete`, `NoData`, `EmptyQueryResponse`.
- OID type decoding (`decode_value`): `BOOL`, `INT2`, `INT4`, `INT8`, `FLOAT4`, `FLOAT8`, `TEXT`, `VARCHAR`, `BYTEA` (`\x...`), and SQL `NULL`.
- Binary-safe pure-Lumen auth crypto: RFC 1321 MD5 (`md5_hex`, `md5_password`), FIPS 180-4 SHA-256, HMAC-SHA-256, PBKDF2-SHA-256, and RFC 7677 SCRAM-SHA-256 (`scram_client_final`).
- TCP client over Lumen `net` (`connect`, `connect_mock`, `query`, `close`) with automatic cleartext and MD5 startup authentication.
- Hostile input guards: max message length (`64 MiB`), max fields (`16384`), truncated header/body/field checks, unterminated C string detection, invalid auth salt length check, port validation (`1..65535`), PBKDF2 iteration bounds (`1..1000000`).

## Not supported

- TLS/SSL negotiation (`SSLRequest`), automatic SCRAM-SHA-256 handshake inside `connect` (helper `scram_client_final` is provided), SCRAM-SHA-256-PLUS channel binding.
- Binary-format column decoding (requests text format), streaming multi-chunk TCP reassembly (>64 KiB single `recv`), `COPY IN`/`COPY OUT`, connection pooling, and DB-API 2.0 cursor wrappers.

## Verification & upstream ground truth

Startup packet hex, simple query hex, MD5 password hash (`md521561af64619ca746c2a6c4d6cbedb30`), and RFC 7677 SCRAM-SHA-256 client-final proof (`qQRLRHGPDGjB+7iVAE7NNi5xEoHKHuLCHPNQ8BTmvds=`) in `tests/postgres_test.lm` matched Python reference outputs byte-for-byte.

## Performance

Parsing 1,000 3-column `DataRow` messages (`35,780` bytes total):

| Implementation | Time (1,000 rows) | Relative |
| --- | --- | --- |
| Python reference (`struct` + UTF-8 decode) | 6.120 ms | 1.00x |
| Lumen `postgres` (bytecode VM, 0.90.0) | 75 ms | 12.3x slower |
| Lumen `postgres` (native LLVM, 0.90.0) | 130 ms | 21.2x slower |
