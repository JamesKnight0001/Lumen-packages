# lumen_web

Pure-Lumen web framework with **zero external dependencies** (built strictly on Lumen's standard library: `net`, `http`, `json`, `crypto`, `compress`, `bytes`, `fs`, `path`, `regex`, `time`, `uuid`). Designed in the spirit of Express/Flask simplicity, FastAPI validation & OpenAPI, and modular unopinionated architecture.

## Install

```sh
lumen add lumen_web
```

## Example

```lumen
import lumen_web as web

fn main():
    let app = web.app_new({"name": "Demo API"})
    let metrics = web.metrics_new()
    web.app_use(app, web.mw_error_handler())
    web.app_use(app, web.mw_request_id())
    web.app_use(app, web.mw_security_headers(nil))
    web.app_use(app, web.mw_cors(nil))
    web.app_use(app, web.mw_metrics(metrics))
    web.add_health_endpoints(app)
    web.enable_openapi(app, "Demo API", "1.0.0")

    web.get(app, "/users/:id:int", get_user, {"summary": "Get user by numeric ID"})

    let tc = web.test_client(app)
    let r = web.tc_get(tc, "/users/42")
    print(r["status"], r["body"])
    # To serve live TCP: web.serve(app, "127.0.0.1", 8080)

fn get_user(req: map) -> map:
    return web.json_resp(200, {"id": req["params"]["id"], "name": "Ada"})
```

Run the bundled demo:

```sh
lumen run examples\demo.lm
```

## Supported features

- **HTTP/1.0 & HTTP/1.1 (`src/http_proto.lm`)**: strict request parser with hostile-input limits (headers, body, header count), smuggling guards (rejects duplicate `Content-Length` and simultaneous `Transfer-Encoding` + `Content-Length`), CRLF injection guard, chunked decoder/encoder, cookies (`Set-Cookie` attributes), SSE formatter, content negotiation, and `request_new` / response builders (`text`, `html`, `json_resp`, `bytes_resp`, `redirect`, `error_resp`, `sse`).
- **Routing & OpenAPI (`src/router.lm`)**: static, dynamic (`:id`), typed (`:id:int`), wildcard (`*path`), regex (`re:...`), route groups & mounting, host/subdomain virtual hosting (`*.example.com`), priorities, named routes + `url_for`, `405 Method Not Allowed` with `Allow`, OpenAPI `3.0.3` spec generator, and `/docs` HTML viewer.
- **Middleware & Diagnostics (`src/middleware.lm`)**: composable onion pipeline, logger, request ID (`uuid.v4`), CORS (preflight + headers), security headers (HSTS/CSP/XFO/nosniff/Referrer-Policy), fixed-window rate limiter (`429` + `Retry-After`), gzip response compression (`compress.gzip`), HMAC-SHA256 CSRF protection (`crypto.ct_eq`), error handler, and Prometheus metrics export.
- **Auth & Authorization (`src/auth.lm`)**: HTTP Basic, Bearer token, API key (`crypto.ct_eq`), HS256 JWT (`jwt_sign` / `jwt_verify` with expiration), session store & middleware, and RBAC (`mw_require_role`, `mw_require_permission`).
- **HTML Templates (`src/template.lm`)**: pluggable template engine with XSS escaping, raw `{{{ html }}}`, dotted lookups, filters (`upper`, `lower`, `trim`, `length`, `json`, `default`, `raw`), `{% if %}` / `{% else %}` / `{% endif %}`, `{% for x in list %}` / `{% endfor %}`, `{% include %}`, inheritance (`{% extends %}` / `{% block %}`), caching, and hot reload.
- **Static Files & VFS (`src/static_files.lm`)**: 30+ MIME types + custom map, strict path traversal guard (blocks `..`, `\`, NUL bytes, root escape), ETag & `If-None-Match` (`304`), `Cache-Control`, HTTP Range (`206` / `416`), index files, optional directory listing, SPA fallback, and in-memory virtual filesystem (`vfs_new`, `vfs_add`, `vfs_handler`).
- **Request Body & Validation (`src/body.lm`)**: JSON, URL-encoded form, and `multipart/form-data` (fields + files) parsers, plus FastAPI-style `validate_schema` (`required`, `type`, `min`, `max`, `min_len`, `max_len`, `pattern`, `enum`, nested `properties`).
- **Real-Time WebSockets (`src/ws.lm`)**: pure-Lumen SHA-1 + exact RFC 6455 `ws_accept_key` & handshake response (`101 Switching Protocols`), RFC 6455 frame codec (`ws_encode_frame` / `ws_decode_frame` with 7/16/64-bit lengths & mask XOR), and room/channel broadcast hub.
- **App, Server, Testing & Proxy (`src/server.lm`)**: DI `services`, lifecycle hooks (`startup`, `shutdown`, `request`, `response`, `error`), `/health`/`/ready`/`/live`, in-process `test_client`, live TCP HTTP/1.1 server driven by `net.poll_many` (`serve`, `serve_socket_n`), and `proxy_pass` via `http.request_ex`.

## Not supported

Features requiring native OS/runtime APIs not yet exposed by Lumen 0.90.0:

- Native HTTPS/TLS server termination, mutual TLS, and `wss://` (terminate TLS behind Nginx/Caddy/reverse proxy until Lumen adds TLS server sockets).
- HTTP/2 and HTTP/3 / QUIC protocols.
- Multithreaded worker pools, CPU affinity, and true async I/O event loops beyond single-threaded `net.poll_many`.
- Kernel zero-copy `sendfile` transmission and Brotli / Zstandard HTTP response compression (gzip is supported via `compress.gzip`).
- IPv6 sockets (Lumen `net` is IPv4 Winsock on Windows).
- Full OAuth 2.0 / OpenID Connect provider flows, OpenTelemetry exporter, and built-in hot-restart file watcher daemon.
- Persistent live WebSocket TCP loop inside `serve()` (handshake, RFC 6455 frame codec, and room hub are implemented and tested; pair with `net` sockets for custom WS loops).

## Verification

Verified in `packages/lumen_web` with `lumen pkg check .`, `lumen run examples\demo.lm`, and `lumen test --all-backends` across `interp`, `vm`, `llvm`, and `asm`. Test vectors include the official RFC 6455 WebSocket accept key (`dGhlIHNhbXBsZSBub25jZQ==` -> `s3pPLMBiTxaQ9kYGzzhZRbK+xOo=`), HTTP smuggling rejection, directory traversal rejection, live loopback TCP HTTP/1.1 round-trip, HS256 JWT sign/verify/expiry, multipart upload parsing, schema validation, ETag/Range `304`/`206`, template inheritance, rate limiting, CORS, CSRF, and Prometheus metrics.
