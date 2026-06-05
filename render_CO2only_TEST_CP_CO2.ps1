# 依次为 TEST、CP_CO2：extract -> VMD bmp -> mp4（数据在桌面 CO2only_5x5x10）
param(
    [int]$Skip = 25,
    [string[]]$Runs = @("TEST", "CP_CO2")
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $here

$desktopRoot = $env:DATA_ROOT
if (-not $desktopRoot) {
    Write-Host "Set DATA_ROOT to the folder containing CO2only_5x5x10 / CO2_CP_5x5x10."
    exit 1
}

$vmd = $null
if ($env:VMD_EXE -and (Test-Path $env:VMD_EXE)) { $vmd = $env:VMD_EXE }
if (-not $vmd) {
    $c = Get-Command vmd.exe -ErrorAction SilentlyContinue
    if ($c) { $vmd = $c.Source }
}
if (-not $vmd) {
    foreach ($p in @("C:\Program Files\VMD\vmd.exe", "C:\Program Files (x86)\VMD\vmd.exe")) {
        if (Test-Path $p) { $vmd = $p; break }
    }
}
if (-not $vmd) { throw "vmd.exe not found" }

$extract = Join-Path $here "extract_trj_frames.ps1"
$tcr = Join-Path $here "render_yz_from_pdb_frames.tcl"
$enc = Join-Path $here "encode_bmp_to_mp4.ps1"
foreach ($x in @($extract, $tcr, $enc)) {
    if (-not (Test-Path $x)) { throw "missing $x" }
}

foreach ($Run in $Runs) {
    Write-Host ""
    Write-Host "========== $Run =========="

    Write-Host "--- extract (skip=$Skip) ---"
    & $extract -Run $Run -Skip $Skip
    if (-not $?) { Write-Warning "extract failed for $Run"; continue }

    Write-Host "--- VMD ---"
    & $vmd -dispdev OpenGL -size 1600 1200 -e $tcr -args $Run

    $fd = Join-Path $desktopRoot "CO2only_5x5x10\$Run\analysis_results\vmd_movie_yz"
    Write-Host "--- ffmpeg -> ${Run}_yz.mp4 ---"
    & $enc -Run $Run -FrameDir $fd
}

Write-Host ""
Write-Host "Done. Videos under each folder: analysis_results\vmd_movie_yz\*_yz.mp4"
