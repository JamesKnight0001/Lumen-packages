# yaml

Pure Lumen YAML 1.1 parser and emitter ported from [PyYAML](https://github.com/yaml/pyyaml) `6.0.3` (MIT License, commit `49790e73684bebad1df05ef8d828fa12f685bffb`).

## Install

```sh
lumen add yaml
```

## Example

```lumen
import yaml

fn main():
    let config = "
defaults: &defaults
  timeout: 30
  retries: 3
  enabled: true

service:
  <<: *defaults
  name: api
  retries: 5
  tags: [http, json]
"
    let data = yaml.safe_load(config)
    print(data["service"]["name"], data["service"]["timeout"], data["service"]["retries"])
    print(yaml.safe_dump(data["service"]))
    let docs = yaml.safe_load_all("a: 1\n---\nb: 2\n...\n")
    print("docs:", len(docs), docs[0]["a"], docs[1]["b"])
```

## Supported features

- Public API: `yaml.parse`, `yaml.safe_load`, `yaml.safe_load_all`, `yaml.dump`, `yaml.safe_dump`, `yaml.safe_dump_all`.
- PyYAML 6.0.3 scalar resolution:
  - Nulls: empty, `~`, `null`, `Null`, `NULL`.
  - Booleans: `true`/`True`/`TRUE`, `false`/`False`/`FALSE`, `yes`/`Yes`/`YES`, `no`/`No`/`NO`, `on`/`On`/`ON`, `off`/`Off`/`OFF` (`y`/`Y`/`n`/`N` remain strings as in PyYAML 6.0.3).
  - Integers: decimal, `+`/`-`, underscores, hex (`0x...`), YAML 1.1 octal (`017`), binary (`0b...`), sexagesimal (`1:30`).
  - Floats: decimal, leading dot (`.5`), exponent (`1.5e-3`, `1.5e+3`), underscores, sexagesimal floats, `.inf`, `+.inf`, `-.inf`, `.nan`/`.NaN`/`.NAN`.
- Single-quoted (`''` escape, multiline folding) and double-quoted strings (`\0`, `\a`, `\b`, `\t`, `\n`, `\v`, `\f`, `\r`, `\e`, `\ `, `\"`, `\/`, `\\`, `\N`, `\_`, `\L`, `\P`, `\xXX`, `\uXXXX`, `\UXXXXXXXX`, line continuation `\<newline>`).
- Block scalars: `|`, `|-`, `|+`, `>`, `>-`, `>+`, optional explicit indentation indicators (`1`-`9`).
- Block mappings and sequences, compact `- key: value` and `- - item`, flow sequences `[...]` and mappings `{...}` (multiline, trailing commas, comments), plain multiline scalars.
- Anchors (`&name`), aliases (`*name`), and merge keys (`<<: *a`, `<<: [*a, *b]`).
- Core YAML tags: `!!str`, `!!null`, `!!bool`, `!!int`, `!!float`, `!!seq`, `!!map`.
- Multi-document streams (`---`, `...`), `%YAML 1.1`/`1.2` directive validation, CRLF and LF line endings.
- Hostile input guards: rejects tab indentation, unclosed quotes/flow collections, undefined or cyclic aliases, nesting depth > 128, node/alias expansion > 100,000 (billion-laughs defense), invalid escapes, unknown directives, and unsafe/unsupported tags (e.g. `!!python/*`).

## Not supported

- Unsafe constructors (`yaml.unsafe_load`, `!!python/*` tags) and arbitrary custom tags (raises an error).
- Custom `%TAG` directive prefixes (raises an error).
- Complex non-scalar mapping keys (e.g. `? [a, b]`) (raises an error).
- Native date/datetime objects for ISO timestamps (`2024-01-15` is returned as a string).
- Cyclic container references (`&a [*a]` raises an error instead of creating a cyclic object).
- Emitter anchors/aliases (values are emitted expanded) and emitter flow-style options.

## Verification & upstream ground truth

All expected test values in `tests/yaml_test.lm` were checked directly against **Python 3.11.0** with **PyYAML 6.0.3** (`49790e73684bebad1df05ef8d828fa12f685bffb`), including PyYAML 6.0.3 specifics (`y`/`Y`/`n`/`N`, `0o17`, and `-.5` staying strings, merge key precedence, block scalar chomping/folding, and Unicode escape sequences).

## Performance

Parsing a realistic 506-line (9,623-byte) YAML configuration with 100 nested records, repeated 20 times (after 1 warmup call), on this Windows machine:

| Implementation | Time (20 parses) | Relative |
| --- | --- | --- |
| PyYAML 6.0.3 (`yaml.safe_load`, Python 3.11.0) | 1541.16 ms | 1.00x |
| Lumen `yaml.safe_load` (bytecode VM, 0.90.0) | 1204 ms | 1.28x faster |
| Lumen `yaml.safe_load` (native LLVM, 0.90.0) | 412 ms | 3.74x faster |

## Known compiler issue workaround

Non-ASCII `\uXXXX`/`\UXXXXXXXX`/`\xXX` escapes encode UTF-8 bytes explicitly using `bytes.buf_*` rather than `chr(codepoint)` to work around `plan/workbench/packages/bugs/2026-12-23-chr-non-ascii-mismatch.md`.
