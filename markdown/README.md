# markdown

Pure Lumen CommonMark parser and HTML renderer ported from [cmark](https://github.com/commonmark/cmark) `0.31.2` (BSD-2-Clause, commit `eec0eeba6d31189fd828314576494566d539b1e3`).

## Install

```sh
lumen add markdown
```

## Example

```lumen
import markdown

fn main():
    let doc = "
# Hello Lumen

A paragraph with *emphasis*, **strong**, and `code()`.

- item one
- item two

> quoted line

```lumen
print(\"hi\")
```

[Lumen](https://github.com/JamesKnight0001/Lumen \"Repo\")
"
    print(markdown.to_html(doc))
```

## Supported features

- Public API: `markdown.parse`, `markdown.render_html`, `markdown.to_html` (safe mode default), `markdown.to_html_unsafe`.
- Block syntax: ATX headings (`#`–`######`, optional closing `#`), setext headings (`===`, `---`), thematic breaks (`***`, `---`, `___`), fenced code blocks (`` ``` `` and `~~~`, info string language class), indented code blocks, nested block quotes, bullet (`-`, `+`, `*`) and ordered (`1.`, `1)` with `start`) lists (tight, loose, nested), link reference definitions, HTML blocks, and paragraphs.
- Inline syntax: emphasis (`*`, `_`) and strong emphasis (`**`, `__`) with CommonMark flanking and rule-of-3 matching, code spans, inline links and images (angle-bracket destinations, balanced parens, titles), reference links and images (full, collapsed, shortcut), autolinks (`<https://...>`, `<user@example.com>`), inline HTML, backslash escapes, hard/soft line breaks, numeric character references (`&#123;`, `&#x1F600;`), and common HTML5 named entities.
- Security & normalization: CRLF/CR normalization, NUL byte replacement with U+FFFD, safe mode suppresses raw HTML (`<!-- raw HTML omitted -->`) and blocks `javascript:`/`vbscript:`/`file:`/unsafe `data:` URLs.
- Hostile input guards: max block nesting depth `64`, max AST nodes `100,000`, linear-time guard on unmatched backtick runs and brackets.

## Not supported

- Full 2,125-entry HTML5 named entities table (supports numeric `&#...;`/`&#x...;` plus ~30 common named entities).
- GFM extensions (tables, strikethrough, task lists, footnotes).
- Non-HTML renderers (XML, man, LaTeX, CommonMark) and `CMARK_OPT_SMART` typographic quotes.
- Lazy blockquote continuation lines and full Unicode punctuation classification (ASCII punctuation/alnum rules are used).

## Verification & upstream ground truth

All 26 expected HTML outputs in `tests/markdown_test.lm` were generated directly from a compiled **cmark `0.31.2`** reference binary (`eec0eeba6d31189fd828314576494566d539b1e3`) using **original** test inputs (no CC-BY-SA `test/spec.txt` examples were copied).

## Performance

Converting a 699-line (13,149-byte) Markdown document to HTML (`20,850` bytes output) 20 times (after 1 warmup call):

| Implementation | Time (20 renders) | Relative |
| --- | --- | --- |
| cmark `0.31.2` (C, `clang -O2`, in-process) | 35.00 ms | 1.00x |
| Lumen `markdown.to_html` (native LLVM, 0.90.0) | 577 ms | 16.5x slower |
| Lumen `markdown.to_html` (bytecode VM, 0.90.0) | 1484 ms | 42.4x slower |

## Known compiler issue workaround

Non-ASCII numeric/named entities and U+FFFD replacement characters encode UTF-8 bytes explicitly with `bytes.buf_*` rather than `chr(codepoint)` to work around `plan/workbench/packages/bugs/2026-12-23-chr-non-ascii-mismatch.md`.
