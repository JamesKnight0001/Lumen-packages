# lumen_requests (v0.1.0)

Comprehensive pure-Lumen HTTP/HTTPS client, session & cookie manager, authentication suite, HTTP/SOCKS4/SOCKS5 proxy layer, caching layer, API client (REST, GraphQL, SOAP, SSE, WebSocket, pagination), HTML5-tolerant DOM parser, CSS & XPath selector engine, secure XML/RSS/Atom/Sitemap parser, structured data extractor, RFC 9309 `robots.txt` & resumable web crawler, file transfer utility, and JSON/JSONL/CSV/XML/SQLite export pipeline — with **zero external dependencies**.

## Install

```sh
lumen add lumen_requests
```

## Example

```lumen
import lumen_requests as req

fn main():
    let sess = req.session_new({
        "user_agent": "MyScraper/1.0",
        "cache": req.cache_memory_new(128),
    })
    let resp = req.session_get(sess, "https://example.com/", nil)
    let doc = req.resp_html(resp)
    let data = req.extract_schema(doc, {
        "title": {"css": "title", "attr": "text"},
        "heading": {"css": "h1", "attr": "text"},
        "links": {"css": "a[href]", "attr": "href", "all": true, "resolve_url": true},
    }, resp["url"])
    print(data)
    req.session_close(sess)
```

Run bundled examples:

```sh
lumen run examples\demo.lm
lumen run examples\scraper_pipeline.lm
lumen run examples\api_client_demo.lm
```

## Supported features (16 modules)

- **URL Utilities (`src/url_util.lm`)**: RFC 3986 `url_parse`, `url_build`, `url_normalize`, `url_resolve` (dot-segment collapse), `url_encode`/`url_decode`, `encode_query`/`decode_query`, `url_with_params`, `same_origin`, and `host_matches_no_proxy`.
- **Cookie Jar (`src/cookies.lm`)**: RFC 6265 cookie jar with domain/path/`Secure`/`HttpOnly`/`SameSite`, `Max-Age`/`Expires` HTTP-date parsing, cross-domain rejection, expiry pruning, JSON persistence, and Netscape `cookies.txt` import/export.
- **Auth & Request Signing (`src/auth.lm`)**: pure-Lumen RFC 1321 `md5_hex` and RFC 3174 `sha1_hex` (+ HMAC-SHA1), Basic, Bearer, API Key (header or query), HS256 JWT, HTTP Digest (MD5 & SHA-256 with automatic `401` challenge retry), OAuth 1.0 HMAC-SHA1 signing, OAuth 2.0 PKCE / client credentials / refresh helpers, custom auth hooks, `redact_headers`, and `strip_cross_origin_auth`.
- **Proxies (`src/proxy.lm`)**: `http`, `https`, `socks4`/`4a`, `socks5`/`5h` (RFC 1928 + RFC 1929 user/pass auth), `proxy_from_env`, `no_proxy` matching, HTTP `CONNECT` tunneling, and health-aware `proxy_pool_new`.
- **Caching (`src/cache.lm`)**: memory (LRU/TTL), filesystem, and SQLite cache backends, `Cache-Control` parsing, ETag / `Last-Modified` conditional headers, `304` revalidation, and hit/miss stats.
- **HTTP Client & Wire Helpers (`src/http_wire.lm`, `src/http_client.lm`)**: HTTP/1.0, HTTP/1.1, and HTTPS (delegated via `http.request_ex`), DNS cache (`net.resolve`), Keep-Alive socket pool (per-host cap, `net.poll` bitmask health check), chunked decoding, gzip/deflate/zstd decompression with bomb guard, charset detection, multipart builder (fields + files), redirects (`301`/`302`/`303`/`307`/`308`, history, cookie forwarding, cross-origin auth stripping), exponential backoff retries + `Retry-After`, lifecycle hooks, error classification, timings (`dns_ms`, `connect_ms`, `ttfb_ms`, `total_ms`), session export/import, and pluggable custom `transport`.
- **API Client (`src/api_client.lm`)**: REST client (`api_get/post/put/patch/delete`), GraphQL queries, SOAP envelopes & calls, offset/cursor/`Link`-header pagination, SSE stream parser (`sse_parse_stream`/`sse_get`), WebSocket client wrappers (`ws.*`), sequential `batch_request`, and native multi-threaded `parallel_request` (`thread.spawn`).
- **HTML5 DOM Parser (`src/html_parser.lm`)**: tolerant HTML5 parser with void/raw-text elements, malformed tag recovery, UTF-8 safe entity decode (`bytes.buf_*`, never `chr()` > 127), nesting/node limits, ID-indexed DOM navigation, mutation, HTML serialization, pretty-printing, and search.
- **CSS & XPath Selectors (`src/selectors.lm`)**: CSS (`*`, tag, `#id`, `.class`, `[attr]` operators + `i`, combinators ` ` `>` `+` `~`, lists `,`, `:first-child`, `:last-child`, `:only-child`, `:nth-child`, `:nth-last-child`, `:first-of-type`, `:last-of-type`, `:empty`, `:not`, `:has`, `:contains`, `:checked`, `:disabled`, `:enabled`) and XPath 1.0 subset (`/`, `//`, `.`, `..`, `*`, `@attr`, `text()`, axes, predicates, `contains()`, `starts-with()`, `not()`, `and`/`or`, union `|`).
- **XML, Feeds & Sitemaps (`src/xml_doc.lm`)**: secure XML parser with **XXE & entity-expansion attack rejection**, CDATA handling, namespace lookup (`dom_namespace`), XML serialization, normalized RSS 2.0 / Atom 1.0 feed parser (`parse_feed`), and Sitemap urlset/index parser (`parse_sitemap`).
- **Structured Data Extraction (`src/extract.lm`)**: text, links (URL-resolved), media (img/video/audio), metadata (title, description, canonical, lang, charset, robots, Open Graph, Twitter cards), JSON-LD, Microdata, RDFa, tables, forms, headings, lists, article main-content heuristic, embedded JSON, regex, and declarative `extract_schema`.
- **Robots.txt & Web Crawler (`src/crawler.lm`)**: RFC 9309 `robots_parse`/`robots_allowed`/`robots_crawl_delay`/`robots_sitemaps`, priority-queued crawler with depth/page/domain/regex scoping, URL & SHA-256 content dedup, sitemap seeding, per-domain delay & adaptive `429`/`503` backoff, extractor/item pipelines, and JSON state save/resume.
- **File Transfers (`src/transfer.lm`)**: filename detection (`Content-Disposition`/URL), resumable HTTP Range downloads, segmented downloads, SHA-256 verification, progress callbacks, bandwidth caps, and multipart uploads.
- **Pipelines, Export, Browser Hook & Metrics (`src/data_export.lm`)**: filter/map/sort/group/dedupe/validate helpers, JSON/JSONL/CSV/XML/text/SQLite export & import, pluggable browser-rendering provider interface (`browser_provider_new`/`browser_fetch_html`), structured logger, and request metrics.

## Benchmarks

Measured locally on Windows (`--backend llvm`):

| Workload | Result |
| --- | --- |
| Live loopback HTTP/1.1 Keep-Alive pool reuse + `parallel_request` | `pool_hits=1`, 2 concurrent OS-thread requests passed |
| HTML5 parse + CSS select + URL-resolved schema extract (200 x 20-card catalog pages) | **788.89 ms total (~253 pages/sec)** |

## Runtime notes

- `parallel_request` uses `thread.spawn(fn, arg)` and requires native LLVM/ASM compilation (`lumen build --backend llvm`); `batch_request` works on all 4 backends (`interp`, `vm`, `llvm`, `asm`).
- All non-ASCII HTML/XML entities are encoded to UTF-8 via `bytes.buf_*` rather than `chr()`, ensuring identical output across all 4 engines.

## Not supported

Features requiring OS/runtime APIs not yet available in Lumen 0.90.0:

- HTTP/2 and HTTP/3 / QUIC protocols.
- IPv6 sockets (Windows `net` is IPv4 Winsock only).
- Custom TLS CA bundles, client certificates, mutual TLS, TLS version/cipher suite tuning, and certificate pinning (HTTPS requests delegate to `http.request_ex`).
- Raw-byte socket I/O (`net.send_bytes`/`net.recv_bytes`) — binary HTTP/SOCKS transfers pass through `bytes.to_str`/`bytes.from_str`.
- Brotli decompression (`gzip`, `deflate`, and `zstd_decompress` are wired; Brotli raises a clear error).
- Full OIDC discovery / RS256 JWKS verification (HS256 JWT + OAuth 1.0/2.0 PKCE helpers are included).
- Built-in headless browser engine (use `browser_provider_new` to plug in an external browser automation tool).

## Verification

- `lumen pkg check .` — OK (16 files, all `<= 704` lines).
- `lumen run examples\demo.lm` — passed (`heading=Featured`, `products=2 first=Widget A`, `link0=https://shop.lumen.dev/p/1`, `feed=Lumen Feed items=1`, `md5_abc=900150983cd24fb0d6963f7d28e17f72`).
- `lumen run examples\scraper_pipeline.lm` — passed (`crawled=2 skipped_robots=1`).
- `lumen run examples\api_client_demo.lm` — passed (`stars=420`, `items=3`, `pkce=zw4KEPmH3siYMXj-UrfTOy4xiuFvuSDVlY4Y31ISHgc`).
- `lumen test --all-backends` — 3 test files (9 tests) passed on `interp`, `vm`, `llvm`, and `asm` (`70.86s`).
- Live native LLVM TCP Keep-Alive pool + `parallel_request` + benchmark — `live_tcp_ka_parallel_ok=true pool_hits=1`, `llvm_scrape_200_pages_ms=788.8948 pages_per_sec=253`.
