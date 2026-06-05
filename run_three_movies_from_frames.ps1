# 大轨迹流程：gmx trjconv 导出单帧 PDB -> VMD 逐帧出 PNG（不经由整段 xtc 进内存）
#
#   powershell -ExecutionPolicy Bypass -File .\run_three_movies_from_frames.ps1
#   powershell -ExecutionPolicy Bypass -File .\run_three_movies_from_frames.ps1 -Skip 50

param([int]$Skip = 25)

$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $here
if (-not $env:DATA_ROOT) {
    Write-Host "Set DATA_ROOT to the folder containing CO2only_5x5x10 / CO2_CP_5x5x10."
    exit 1
}

$vmd = $null
if ($env:VMD_EXE -and (Test-Path $env:VMD_EXE)) { $vmd = $env:VMD_EXE }
if (-not $vmd) {
    $cmd = Get-Command vmd.exe -ErrorAction SilentlyContinue
    if ($cmd) { $vmd = $cmd.Source }
}
if (-not $vmd) {
    foreach ($c in @("C:\Program Files\VMD\vmd.exe", "C:\Program Files (x86)\VMD\vmd.exe")) {
        if (Test-Path $c) { $vmd = $c; break }
    }
}
if (-not $vmd) {
    Write-Host "vmd.exe not found."
    exit 1
}

$extract = Join-Path $here "extract_trj_frames.ps1"
$tcr = Join-Path $here "render_yz_from_pdb_frames.tcl"
if (-not (Test-Path $extract)) { Write-Host "Missing $extract"; exit 1 }
if (-not (Test-Path $tcr)) { Write-Host "Missing $tcr"; exit 1 }

$runs = @("TEST", "CP_CO2", "CP_CO2_binary_hydrate")

foreach ($r in $runs) {
    Write-Host "=== extract PDB frames $r (skip=$Skip) ==="
    & $extract -Run $r -Skip $Skip
    # Windows PowerShell: $LASTEXITCODE 常被上一个外部程序（如上轮的 vmd）占用，对 .ps1 不可靠；用 $? 判断本轮 extract
    if (-not $?) { Write-Warning "extract failed for $r"; continue }

    Write-Host "=== VMD PNG from PDB frames $r ==="
    & $vmd -dispdev OpenGL -size 1600 1200 -e $tcr -args $r
    if ($LASTEXITCODE -ne 0) { Write-Warning "VMD exit code $LASTEXITCODE for $r (often nonzero even if OK; check PNG folder)" }
}

Write-Host 'Done. BMP frames: analysis_results\vmd_movie_yz\ (then png_to_mp4.bat)'
