$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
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
Write-Host "Using VMD: $vmd"
& $vmd -dispdev OpenGL -size 1600 1200 -e (Join-Path $PSScriptRoot "render_yz_from_pdb_frames.tcl") -args CP_CO2_binary_hydrate
