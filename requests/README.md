# requests

A small HTTP client for Lumen, modeled on Python's `requests`. Built on the
`net` module (plain TCP), so it speaks **HTTP/1.1 only** — there is no TLS, and
`https://` URLs raise. Windows-only (like `net`).

## Install

```
lumen install requests
```

Then `import requests` from your program.

## Quick start

```lumen
import requests

fn main():
    let r = requests.get("http://example.com", {})
    print(r.status)        # 200
    print(r.ok)            # true (any 2xx)
    print(r.body)
```

## API

Every call returns a `Response`. Headers are a **map** — pass `{}` for none.
Request bodies are **strings**.

| Function | Sends |
|----------|-------|
| `requests.get(url, headers)` | GET |
| `requests.delete(url, headers)` | DELETE |
| `requests.head(url, headers)` | HEAD |
| `requests.post(url, body, headers)` | POST with a string body |
| `requests.put(url, body, headers)` | PUT with a string body |
| `requests.patch(url, body, headers)` | PATCH with a string body |
| `requests.post_json(url, obj, headers)` | POST `obj` as JSON (sets `Content-Type`) |
| `requests.put_json(url, obj, headers)` | PUT `obj` as JSON (sets `Content-Type`) |
| `requests.request(method, url, body, headers)` | any method |

`Host`, `Connection: close`, and `Content-Length` are added automatically
unless you set them yourself.

## The Response

| Field | Meaning |
|-------|---------|
| `r.status` | status code, e.g. `200` |
| `r.reason` | reason phrase, e.g. `"OK"` |
| `r.headers` | response headers, keys **lowercased** |
| `r.body` | raw response body (string) |
| `r.ok` | `true` for any 2xx |
| `r.url` | the requested URL |

| Method | Returns |
|--------|---------|
| `r.json()` | body parsed as JSON (`nil` if invalid) |
| `r.header(name)` | one header, case-insensitive (`nil` if absent) |

## Examples

```lumen
import requests

fn main():
    # custom headers
    let r = requests.get("http://api.local/users", {"Authorization": "Bearer xyz"})
    if r.ok:
        for u in r.json():
            print(u["name"])

    # POST JSON, read it back
    let res = requests.post_json("http://api.local/users", {"name": "Ada", "age": 36}, {})
    print(res.status)                 # 201
    print(res.header("Location"))     # /users/1

    # form-style POST with your own Content-Type
    requests.post("http://api.local/login", "user=ada&pw=secret",
                  {"Content-Type": "application/x-www-form-urlencoded"})
```

## Limitations

- **No HTTPS.** `net` has no TLS; `https://` raises. Use `http://`.
- **No redirect following.** A 3xx is returned as-is — read `r.header("location")`
  and request it yourself.
- **No streaming / chunked decoding.** The whole body is read into memory until
  the server closes the connection (`Connection: close`).
- A 15s socket timeout is set per request.
