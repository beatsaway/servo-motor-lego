# Build index.html from index.template.html + V1..V5 fit-demo GLBs.
# All GLBs are inlined as base64 so index.html works when opened directly from disk.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$template = Join-Path $root 'index.template.html'
$output   = Join-Path $root 'index.html'
$versions = @('v1', 'v2', 'v3', 'v4', 'v5')

$html = Get-Content -Raw -Encoding UTF8 $template
$sizes = @()
foreach ($v in $versions) {
  $name = "sg90-lego-fit-demo-$v.glb"
  $glb = Join-Path $root "out\$name"
  if (-not (Test-Path $glb)) { throw "Missing $glb - build the $v fit demo GLB with Sculta first." }
  $key = $v.ToUpper()
  $ph = "__GLB_${key}__"
  if ($html -notmatch [regex]::Escape($ph)) { throw "Placeholder $ph not found in index.template.html" }
  $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($glb))
  $html = $html.Replace($ph, $b64)
  $sizes += "$key $([Math]::Round((Get-Item $glb).Length / 1KB)) KB"
}
[IO.File]::WriteAllText($output, $html, (New-Object System.Text.UTF8Encoding($false)))
$mb = [Math]::Round((Get-Item $output).Length / 1MB, 2)
Write-Host "Built $output ($mb MB: $($sizes -join ', '))"
