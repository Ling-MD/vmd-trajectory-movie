# 依次渲染三套体系的 PNG 序列（VMD + OpenGL）
# 默认：脚本位于 C:\Users\dell\Desktop\vmd，若否则用本 ps1 所在目录。

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $here
if (-not $env:DATA_ROOT) {
    Write-Host "Set DATA_ROOT to the folder containing CO2only_5x5x10 / CO2_CP_5x5x10."
    Write-Host 'Example: $env:DATA_ROOT = "C:\path\to\Desktop"'
    exit 1
}

$vmd = $null
if ($env:VMD_EXE -and (Test-Path $env:VMD_EXE)) {
    $vmd = $env:VMD_EXE
}
if (-not $vmd) {
    $cmd = Get-Command vmd.exe -ErrorAction SilentlyContinue
    if ($cmd) { $vmd = $cmd.Source }
}
if (-not $vmd) {
    foreach ($c in @(
        "C:\Program Files\VMD\vmd.exe",
        "C:\Program Files (x86)\VMD\vmd.exe"
    )) {
        if (Test-Path $c) { $vmd = $c; break }
    }
}
if (-not $vmd) {
    Write-Host "vmd.exe not found: add VMD to PATH, set VMD_EXE, or install under Program Files\VMD."
    exit 1
}

$tcr = Join-Path $here "render_yz_movie.tcl"
if (-not (Test-Path $tcr)) {
    Write-Host "Missing $tcr"
    exit 1
}

$runs = @("TEST", "CP_CO2", "CP_CO2_binary_hydrate")

foreach ($r in $runs) {
    Write-Host "=== VMD $r (cwd=$here) ==="
    & $vmd -dispdev OpenGL -size 1600 1200 -e $tcr -args $r
    if ($LASTEXITCODE -ne 0) { Write-Warning "VMD exit $LASTEXITCODE for $r" }
}

Write-Host 'Done. BMP frames under each system folder: analysis_results\vmd_movie_yz\'
