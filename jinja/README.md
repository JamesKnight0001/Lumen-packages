# jinja

Pure Lumen template engine ported from [Jinja2](https://github.com/pallets/jinja) `3.1.6` (BSD-3-Clause, commit `15206881c006c79667fe5154fe80c01c65410679`).

## Install

```sh
lumen add jinja
```

## Example

```lumen
import jinja

fn main():
    let env = jinja.env_new({
        "base": "<html><body>{% block body %}DEFAULT{% endblock %}</body></html>",
        "page": "{% extends 'base' %}{% block body %}<h1>{{ title|upper }}</h1><ul>{% for item in items %}<li>{{ loop.index }}: {{ item }}</li>{% endfor %}</ul>{% endblock %}",
    }, true)
    let html = jinja.env_render(env, "page", {
        "title": "Lumen & Jinja",
        "items": ["fast", "safe <html/>", "pure Lumen"],
    })
    print(html)
```

## Supported features

- Public API: `jinja.render`, `jinja.render_autoescape`, `jinja.compile`, `jinja.render_compiled`, `jinja.env_new`, `jinja.env_render`, `jinja.env_render_str`, `jinja.escape`, `jinja.safe`.
- Variable interpolation (`{{ expr }}`), dot/bracket access, slicing (`[lo:hi]`), undefined renders `""`, `nil` renders `"None"`, booleans render `"True"`/`"False"`.
- Whitespace control (`{{-`, `-}}`, `{%-`, `-%}`, `{#-`, `-#}`), comments (`{# ... #}`), and `{% raw %}...{% endraw %}`.
- Expressions: `+`, `-`, `*`, `/` (float division), `//` (floor division), `%`, `**`, `~` (string concat), comparisons, `and`/`or`/`not`, `in`/`not in`, ternary `a if c else b`, lists/tuples, dicts, unary `+`/`-`, `range()`.
- Filters: `upper`, `lower`, `capitalize`, `title`, `trim`, `replace`, `length`/`count`, `first`, `last`, `reverse`, `sort`, `unique`, `join`, `default`/`d`, `escape`/`e`, `safe`, `int`, `float`, `string`, `abs`, `round`, `items`, `keys`, `values`, `indent`, `truncate`, `wordcount`, `urlencode`, `tojson`.
- Tests (`is` / `is not`): `defined`, `undefined`, `none`, `true`, `false`, `boolean`, `integer`, `float`, `number`, `string`, `mapping`, `sequence`, `odd`, `even`, `divisibleby`, `lower`, `upper`, `eq`/`equalto`/`sameas`, `ne`, `lt`/`lessthan`, `le`, `gt`/`greaterthan`, `ge`, `in`.
- Control flow & composition: `if`/`elif`/`else`/`endif`, `for`/`else`/`endfor` (with `loop.index`, `loop.index0`, `loop.revindex`, `loop.revindex0`, `loop.first`, `loop.last`, `loop.length`, and multi-target unpacking `for k, v in d|items`), `set` (inline and block), `with`, `filter` blocks, `macro` (with default args), `include`, multi-level `extends` + `block` + `super()`.
- HTML autoescaping (`autoescape = true`), MarkupSafe-compatible `|safe` and `jinja.safe(...)` wrapper (`|escape` is a no-op on already-safe strings; `"` encodes as `&#34;` and `'` as `&#39;`).
- Safety guards: execution step limit (200,000), macro/include call depth limit (32), block/expression nesting depth limit (64), extends depth limit (16), output size limit (10 MB), cycle detection for `include` and `extends`.

## Not supported

- Arbitrary Python object method calls, comprehensions, and attribute assignment.
- `{% import %}` / `{% from ... import %}`, `{% call %}`, `{% do %}`, `{% break %}`/`{% continue %}` extensions, `{% autoescape %}` tag, `namespace()`.
- `loop.cycle`, recursive `for` loops, and `for ... if` inline filters.
- Async templates, filesystem/package loaders (use `env_new` with a map of template strings), and custom filter/test registration.
- Compiled bytecode/native code generation (templates execute via AST evaluation).

## Verification & upstream ground truth

All expected outputs in `tests/jinja_test.lm` were checked directly against **Python 3.11.0** with **Jinja2 3.1.6** (`15206881c006c79667fe5154fe80c01c65410679`), including HTML escaping entities, operator precedence (`-7|abs == 7`), filter edge cases (`truncate`, `indent`, `urlencode`, `round`, `tojson`), `loop.*` fields, and 3-level `extends` + `super()`.

## Performance

Rendering a 500-item HTML table (250 active rows, autoescaped, `18,612` bytes output) 20 times from a pre-compiled template (after 1 warmup render):

| Implementation | Time (20 renders) | Relative |
| --- | --- | --- |
| Jinja2 3.1.6 (Python bytecode + C MarkupSafe, Python 3.11.0) | 36.22 ms | 1.00x |
| Lumen `jinja.render_compiled` (AST eval, native LLVM, 0.90.0) | 91 ms | 2.51x slower |
| Lumen `jinja.render_compiled` (AST eval, bytecode VM, 0.90.0) | 296 ms | 8.17x slower |
