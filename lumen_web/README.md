# lumen_web (v0.2.0)

Production pure-Lumen web framework with **zero external dependencies**, built strictly on Lumen 0.90.0's standard library (`bytes`, `compress`, `crypto`, `datetime`, `decimal`, `encoding`, `fs`, `http`, `json`, `net`, `os`, `path`, `regex`, `sqlite`, `thread`, `time`, `uuid`).

Combines Express/Flask simplicity, FastAPI schema validation & OpenAPI, Drogon/Hyper-style concurrent Keep-Alive & multithreaded TCP servers, W3C distributed tracing / OpenTelemetry, Prometheus histograms, SQLite-backed caching & sessions, load-balanced reverse proxying, OAuth 2.0 PKCE, and RFC 6455 WebSockets with `permessage-deflate`.

## Install

```sh
lumen add lumen_web
```

## Example

```lumen
import datetime
import lumen_web as web

fn main():
    let cfg = web.config_merge(web.config_new("production"), {"name": "My API"})
    let app = web.app_new(cfg)
    let metrics = web.metrics_new()
    let tracer = web.tracer_new("my-api")
    let logs = []
    web.app_provide(app, "metrics", metrics)

    web.app_use(app, web.mw_error_handler())
    web.app_use(app, web.mw_request_id())
    web.app_use(app, web.mw_trace(tracer))
    web.app_use(app, web.mw_security_headers(nil))
    web.app_use(app, web.mw_cors({"credentials": true, "max_age": 600}))
    web.app_use(app, web.mw_compress_ex({"min_bytes": 64, "prefer_zstd": true}))
    web.app_use(app, web.mw_logger(logs))
    web.app_use(app, web.mw_metrics(metrics))
    web.add_health_endpoints(app)
    web.enable_openapi(app, "My API", "0.2.0")

    let v1 = web.version_group(app["router"], "v1", [])
    web.add_route(v1, "GET", "/users/:id:int", get_user, {"summary": "Get user by numeric ID"})

    let tc = web.test_client(app)
    let r = web.tc_get(tc, "/api/v1/users/42")
    print(r["status"], r["body"])
    # Live concurrent Keep-Alive TCP server (all backends):
    #   web.serve(app, "127.0.0.1", 8080)
    # Native OS-thread-per-connection server (LLVM/ASM builds):
    #   web.serve_threaded(app, "127.0.0.1", 8080, 0)

fn get_user(req: map) -> map:
    return web.json_resp(200, {"id": req["params"]["id"], "name": "Ada"})
```

Run bundled examples:

```sh
lumen run examples\demo.lm
lumen run examples\website_app.lm            # live website + REST API on http://127.0.0.1:8080
lumen run examples\website_app.lm -- --check # run built-in website & API self-check
lumen build examples\full_site.lm --backend llvm -o full_site.exe
lumen build examples\reverse_proxy.lm --backend llvm -o reverse_proxy.exe
```

`examples\website_app.lm` serves the static multi-page site in `examples\website\` (`index.html`, `about.html`, `styles.css`, `app.js`) alongside a validated REST API (`/api/info`, `/api/items` CRUD), `/docs`, `/openapi.json`, `/health`, and `/metrics`.

## Supported features (14 modules)

- **Configuration (`src/config.lm`)**: environment presets (`development`, `testing`, `staging`, `production`), deep merge (`config_merge`), `.toml`/`.yaml`/`.yml`/`.json` loading (`config_from_file`), `os.getenv` prefix loader (`config_from_env`), CLI flags (`--host`, `--port`, `--env`, `--workers`, `--log-level`, `--timeout`, `--max-connections`, `--hot-reload`), validation, and live updates.
- **Logging, Tracing & Metrics (`src/logging.lm`)**: structured `json`/`text`/`combined` logger with levels (`LOG_DEBUG`/`INFO`/`WARN`/`ERROR`), W3C `traceparent` parser/propagator, spans & OpenTelemetry JSON export (`otel_export_spans`), and Prometheus metrics (`requests_total`, `errors_total`, `active_connections`, `bytes_in_total`, `bytes_out_total`, latency histogram buckets, per-status counts).
- **Caching & SQLite Persistence (`src/cache.lm`)**: bounded TTL/LRU in-memory cache (`memory_cache_new`), persistent SQLite cache (`sqlite_cache_new`), and persistent SQLite session store (`sqlite_session_store_new` with create/get/renew/destroy/prune).
- **HTTP/1.0 & HTTP/1.1 Protocol (`src/http_proto.lm`)**: strict parser with smuggling guards (duplicate `Content-Length`, simultaneous `Transfer-Encoding` + `Content-Length`), CRLF injection guard, chunked decoder/encoder, cookies & `Set-Cookie`, SSE formatter, RFC 7231 `format_http_date`, trusted-proxy `resolve_client_ip`, `should_keep_alive`, `q=`-weighted `negotiate_content_type`, XML escaping/serialization, streaming responses (`resp_stream`), pagination with RFC 8288 `Link` headers, pluggable `serializer_registry_new`, and `to_f64` helper via `decimal.to_float`.
- **Routing & OpenAPI (`src/router.lm`)**: static, dynamic, typed (`:int`, `:float`, `:uuid`, `:alpha`), wildcard (`*rest`), regex (`re:...`), `route_group`, `version_group` (`/api/<ver>`), `mount_router`, host/subdomain virtual hosting, priorities, named routes + `url_for`, conditional `when:` & custom `matcher:` (`match_route_ex`), `405 Allow`, OpenAPI `3.0.3` generator (with `securitySchemes`, `requestBody`, query params), and Swagger UI HTML.
- **Middleware (`src/middleware.lm`)**: composable onion pipeline, `mw_when`, `mw_compose`, `mw_request_id`, `mw_logger`, `mw_trace`, `mw_cors` (credentials, `max_age`, `expose_headers`), `mw_security_headers`, `mw_rate_limit_ex` (trusted proxies), `mw_compress_ex` (`zstd` when smaller, falling back to `gzip` and `deflate`), response-cloning `mw_cache`, `mw_validate` (`422`), HMAC-SHA256 `mw_csrf`, `mw_error_handler`, and `mw_metrics`.
- **Auth, Cookies, OAuth2/PKCE & RBAC (`src/auth.lm`)**: Basic, Bearer, API key (`crypto.ct_eq`), HS256 JWT (`jwt_sign` / `jwt_verify_ex` with `exp`, `nbf`, `iss`, `aud`), HMAC-signed cookies (`cookie_sign` / `cookie_verify`), OAuth 2.0 PKCE challenge / auth URL / token exchange helpers, memory & SQLite session middleware (`mw_session_ex`), custom auth provider hooks (`mw_custom_auth`), policy middleware (`mw_policy`), and RBAC (`mw_require_role`, `mw_require_permission`).
- **HTML Templates (`src/template.lm`)**: XSS escaping, raw `{{{ html }}}`, dotted lookups, numeric/bool/string literals, filters (`upper`, `lower`, `capitalize`, `trim`, `length`, `json`, `join`, `truncate`, `default`, `raw`) + custom `template_register_filter`/`template_register_fn`, `{% if %}`/`{% elif %}`/`{% else %}` with numeric `<`/`>`/`<=`/`>=`, `{% for %}` with `loop` metadata (`index`, `index0`, `first`, `last`, `length`), `{% include %}`, `{% extends %}`/`{% block %}`/`{{ super() }}`, and mtime-based disk hot reloading (`fs.stat`).
- **Static Files, Hybrid VFS & Virtual Hosting (`src/static_files.lm`)**: 30+ MIME types + custom map, traversal & symlink escape prevention (`fs.stat` + `fs.readlink`), ETag/`304` & `Last-Modified`/`If-Modified-Since` `304`, HTTP Range (`206`/`416`, including suffix `bytes=-N`), `serve_download`, `stream_file_chunks`, SPA fallback, directory listing, in-memory VFS, `hybrid_static_handler`, `custom_static_handler`, and `vhost_handler`.
- **Body Parsing & Schema Validation (`src/body.lm`)**: JSON, XML (`encoding.xml_parse`), URL-encoded form, and `multipart/form-data` (`parse_multipart_ex` with file count/size limits), `sanitize_filename`, `save_uploaded_file`, FastAPI-style `validate_schema` (including `default`, nested `properties`, and full `items` rules), and `validate_response_schema`.
- **HTTP Client, Reverse Proxy & Load Balancer (`src/client.lm`)**: keep-alive socket-pooled HTTP/1.1 client with DNS resolution (`net.resolve`) & redirects, `proxy_pass_ex` (`X-Forwarded-*`, hop-by-hop stripping, `Location` rewrite), and Load Balancer (`round_robin`, `weighted`, `least_connections`, unhealthy node skipping, custom picker) + `lb_proxy_handler`.
- **Real-Time WebSockets, SSE Broker & Long Polling (`src/ws.lm`)**: pure-Lumen SHA-1 RFC 6455 handshake with subprotocol & `permessage-deflate` negotiation (`ws_handshake_response_ex`), RFC 7692 compressed frame encode/decode (`RSV1` + `compress.deflate`/`inflate`), ping/pong/close frame builders, fragmentation reassembly (`ws_reassemble_frames`), live `ws_serve_conn` loop, room hub, `sse_broker_new`, and `long_poll_new`.
- **App, Plugins, Server, Test Client & Benchmark (`src/server.lm`)**: DI services, full lifecycle event bus + custom events (`app_on`/`app_emit`), `app_plugin`, `app_error_page`, replaceable router/parser/template engine/error handler, cookie-jar `test_client` (`tc_get/post/put/patch/delete/options/head/clear_cookies`), `bench_route`, multi-instance `server_bind` (`net.local_port`), concurrent multi-client Keep-Alive `net.poll_many` server (`serve_socket_n`/`serve`, with framing buffer, slow-client idle eviction, `503` max-connection backpressure, streaming chunked output, and WebSocket upgrade handoff), and multithreaded `serve_threaded_socket`/`serve_threaded` (via `thread.spawn`).

## Benchmarks

Measured locally on Windows using `web.bench_route` (in-process full request pipeline: routing, params, handler, response):

| Scenario | Iterations | Total ms | Avg us/req | Req/s |
| --- | ---: | ---: | ---: | ---: |
| `examples\demo.lm` full middleware stack (interp) | 200 | — | — | **4,390** |
| Route `/n/:n:int` (LLVM native `--backend llvm`) | 1,000 | 258.37 | 258.37 | **3,870** |

## Runtime notes

- `serve_threaded` / `serve_threaded_socket` use `thread.spawn` and require native compilation (`lumen build --backend llvm` or `asm`); `serve` / `serve_socket_n` use `net.poll_many` and work on all 4 backends (`interp`, `vm`, `llvm`, `asm`).
- In Lumen 0.90.0, `compress.zstd_compress(raw, level)` currently emits a stored frame with 9 bytes of overhead (e.g. `1020 B -> 1029 B`), so `mw_compress_ex` safely declines to expand responses and falls back to `gzip` (`1020 B -> 63 B`) or `deflate` when offered in `Accept-Encoding`.

## Not supported

Features requiring OS/runtime APIs not yet available in Lumen 0.90.0:

- Native HTTPS/TLS server termination, mutual TLS, and `wss://` (terminate TLS behind Nginx/Caddy until Lumen exposes TLS server sockets).
- HTTP/2 and HTTP/3 / QUIC protocols.
- IPv6 sockets (Lumen `net` uses IPv4 Winsock on Windows).
- Kernel zero-copy `sendfile` transmission.
- Brotli HTTP response compression (gzip and deflate compress; zstd API is wired and skips non-shrinking frames).
- Automatic OS file-watcher hot-restart daemon (template mtime hot reload works per request via `fs.stat`).
- Full OIDC discovery / JWKS RS256 verification (HS256 JWT + OAuth 2.0 PKCE code/URL/exchange helpers are included).

## Verification

Verified in `packages/lumen_web`:
- `lumen pkg check .` — OK (14 files, all `<= 606` lines).
- `lumen run examples\demo.lm` — passed (`home=200 encoding=gzip`, `sqlite_session_ok=true`, `openapi_ok=true`, `otel_spans=203`, `metrics_requests=203`, `bench_rps=4390`).
- `lumen test --all-backends` — 2 test files (11 tests total) passed on `interp`, `vm`, `llvm`, and `asm` (`88.85s`).
- Live native LLVM `serve_threaded_socket` loopback test — `threaded_ok=true accepted=2`.
- `lumen build --backend llvm` — `examples\full_site.lm` and `examples\reverse_proxy.lm` both compiled cleanly (`exit=0`).
