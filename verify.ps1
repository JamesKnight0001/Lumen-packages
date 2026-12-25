param(
  [string]$LumenBin = $env:LUMEN_BIN
)

$ErrorActionPreference = 'Stop'
if (-not $LumenBin) {
  $LumenBin = (Resolve-Path (Join-Path $PSScriptRoot '..\Lumen\compiler\target\debug\lumen.exe')).Path
}
if (-not (Test-Path $LumenBin)) {
  throw "Lumen binary not found at $LumenBin"
}

Write-Host "Using compiler: $LumenBin"
& $LumenBin --version

$pkgs = @('strutil', 'testkit', 'url', 'csv', 'yaml', 'jinja', 'markdown', 'msgpack', 'linmath', 'stb_image', 'stb_rect_pack', 'stb_truetype', 'imgui', 'cgltf', 'box2d', 'qrcode', 'redis', 'postgres', 'tiktoken', 'lumen_web', 'lumen_requests', 'lumen_image', 'lumen_plot', 'lumen_view', 'lumen_numpy', 'lumen_dataframe', 'lumen_terminal')
foreach ($p in $pkgs) {
  $dir = Join-Path $PSScriptRoot $p
  Write-Host "`n=== Verifying package: $p ==="
  & $LumenBin pkg check $dir
  if ($LASTEXITCODE -ne 0) { throw "lumen pkg check failed for $p" }

  Push-Location $dir
  try {
    & $LumenBin test --all-backends
    if ($LASTEXITCODE -ne 0) { throw "lumen test --all-backends failed for $p" }
    & $LumenBin run examples\demo.lm
    if ($LASTEXITCODE -ne 0) { throw "example demo failed for $p" }
  } finally {
    Pop-Location
  }
}

# Integration test: both url.parse() and csv.parse() in the same program via lumen.toml path deps
$tmpApp = Join-Path ([System.IO.Path]::GetTempPath()) ("lumen-pkg-e2e-" + [System.Guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path (Join-Path $tmpApp 'src') -Force | Out-Null
try {
  $urlPath = (Join-Path $PSScriptRoot 'url').Replace('\', '/')
  $csvPath = (Join-Path $PSScriptRoot 'csv').Replace('\', '/')
  @"
[package]
name = "e2e_app"
version = "0.1.0"
entry = "src/main.lm"

[dependencies]
url = { path = "$urlPath" }
csv = { path = "$csvPath" }
"@ | Set-Content -Path (Join-Path $tmpApp 'lumen.toml') -Encoding UTF8

  @"
import url
import csv

fn main():
    let u = url.parse("https://lumen.dev:443/pkg?name=csv")
    let rows = csv.parse("pkg,ver\nurl,0.1.0\ncsv,0.1.0")
    print(u["host"] + ":" + rows[1][0] + ":" + rows[2][0] + ":" + u["params"]["name"])
"@ | Set-Content -Path (Join-Path $tmpApp 'src\main.lm') -Encoding UTF8

  Push-Location $tmpApp
  try {
    Write-Host "`n=== Cross-package collision-free test (url.parse + csv.parse) ==="
    $interpOut = (& $LumenBin run) | Out-String
    if ($LASTEXITCODE -ne 0) { throw "e2e interp run failed" }
    & $LumenBin build -o e2e_app.exe
    if ($LASTEXITCODE -ne 0) { throw "e2e native build failed" }
    $nativeOut = (& .\e2e_app.exe) | Out-String
    if ($LASTEXITCODE -ne 0) { throw "e2e native run failed" }

    if ($interpOut.Trim() -ne "lumen.dev:url:csv:csv") {
      throw "unexpected interp output: '$($interpOut.Trim())'"
    }
    if ($nativeOut.Trim() -ne $interpOut.Trim()) {
      throw "interp vs native mismatch: '$($interpOut.Trim())' vs '$($nativeOut.Trim())'"
    }
    Write-Host "E2E OK (interp == native): $($nativeOut.Trim())"
  } finally {
    Pop-Location
  }
} finally {
  Remove-Item -Path $tmpApp -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "`nALL PACKAGES AND SCOPED MODULE TESTS PASSED."
