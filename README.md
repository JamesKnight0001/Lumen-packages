## WARNING
I am too lazy to recreate everything that python has, all packages here is AI generated, THERE might be bugs in them, 
This is only created as a demo to check if Lumen install works, and venv.

# Lumen packages

A package registry for the [Lumen](https://github.com/JamesKnight0001/Lumen)
language. Each package is a single `.lm` module living at `<name>/<name>.lm` —
the exact layout `lumen install <name>` expects.

## Install a package

By name (after pointing `LUMEN_REGISTRY` at this repo's raw URL):

```sh
export LUMEN_REGISTRY=https://raw.githubusercontent.com/JamesKnight0001/Lumen-packages/main
lumen install requests
```

Or by direct URL, with no registry configured:

```sh
lumen install https://raw.githubusercontent.com/JamesKnight0001/Lumen-packages/main/requests/requests.lm
```

Either way the module lands in `lumen_modules/` and the dependency is recorded
in your project's `lumen.pkg`, so a later bare `lumen install` is reproducible.
Then just `import requests` from your program.

## Packages

| Package | What it does |
|---------|--------------|
| [`requests`](requests/) | HTTP client modeled on Python's `requests` (built on `net`) |

## Layout

```
<name>/
  <name>.lm     the module (this is what gets installed)
  README.md     docs
  example.lm    runnable demo (optional)
```

A package may declare transitive package dependencies with a
`#!dep <name> <source>` comment line near its top; `lumen install` follows them.
Packages that only use built-in modules (`net`, `json`, `math`, ...) need none.
