#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LUMEN_BIN="${LUMEN_BIN:-$SCRIPT_DIR/../Lumen/compiler/target/debug/lumen}"

if [ ! -x "$LUMEN_BIN" ]; then
  echo "error: Lumen binary not found at $LUMEN_BIN" >&2
  exit 1
fi

echo "Using compiler: $LUMEN_BIN"
"$LUMEN_BIN" --version

for p in strutil testkit url csv yaml jinja markdown msgpack linmath stb_image stb_rect_pack stb_truetype imgui cgltf box2d qrcode redis postgres tiktoken lumen_web lumen_requests lumen_image lumen_plot lumen_view lumen_numpy lumen_dataframe lumen_terminal; do
  dir="$SCRIPT_DIR/$p"
  echo ""
  echo "=== Verifying package: $p ==="
  "$LUMEN_BIN" pkg check "$dir"
  (
    cd "$dir"
    "$LUMEN_BIN" test --all-backends
    "$LUMEN_BIN" run examples/demo.lm
  )
done

tmp_app="$(mktemp -d "${TMPDIR:-/tmp}/lumen-pkg-e2e.XXXXXX")"
trap 'rm -rf "$tmp_app"' EXIT INT TERM
mkdir -p "$tmp_app/src"

cat > "$tmp_app/lumen.toml" <<EOF
[package]
name = "e2e_app"
version = "0.1.0"
entry = "src/main.lm"

[dependencies]
url = { path = "$SCRIPT_DIR/url" }
csv = { path = "$SCRIPT_DIR/csv" }
EOF

cat > "$tmp_app/src/main.lm" <<'EOF'
import url
import csv

fn main():
    let u = url.parse("https://lumen.dev:443/pkg?name=csv")
    let rows = csv.parse("pkg,ver\nurl,0.1.0\ncsv,0.1.0")
    print(u["host"] + ":" + rows[1][0] + ":" + rows[2][0] + ":" + u["params"]["name"])
EOF

(
  cd "$tmp_app"
  echo ""
  echo "=== Cross-package collision-free test (url.parse + csv.parse) ==="
  interp_out="$("$LUMEN_BIN" run)"
  "$LUMEN_BIN" build -o ./e2e_app
  native_out="$(./e2e_app)"
  if [ "$interp_out" != "lumen.dev:url:csv:csv" ]; then
    echo "error: unexpected interp output: '$interp_out'" >&2
    exit 1
  fi
  if [ "$native_out" != "$interp_out" ]; then
    echo "error: interp vs native mismatch: '$interp_out' vs '$native_out'" >&2
    exit 1
  fi
  echo "E2E OK (interp == native): $native_out"
)

echo ""
echo "ALL PACKAGES AND SCOPED MODULE TESTS PASSED."
