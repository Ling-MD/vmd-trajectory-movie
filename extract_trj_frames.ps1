# 用 GROMACS trjconv 把 md.xtc 按步长导出为单帧 PDB（避免 VMD 一次载入整段轨迹）
#
# 用法（在 C:\Users\dell\Desktop\vmd 下）：
#   powershell -ExecutionPolicy Bypass -File .\extract_trj_frames.ps1 -Run CP_CO2_binary_hydrate -Skip 25
#
# 依赖：PATH 中有 gmx（或安装 GROMACS 并配置好环境）
# 输出：<basedir>\analysis_results\vmd_movie_yz\frames_pdb\conf0.pdb, conf1.pdb, ...

param(
    [Parameter(Mandatory = $true)][ValidateSet("TEST", "CP_CO2", "CP_CO2_binary_hydrate")][string]$Run,
    [int]$Skip = 25
)

$ErrorActionPreference = "Stop"

$desktopRoot = $env:DATA_ROOT
if (-not $desktopRoot) {
    Write-Host "Set DATA_ROOT to the folder containing CO2only_5x5x10 / CO2_CP_5x5x10."
    exit 1
}

$map = @{
    "TEST"                  = Join-Path $desktopRoot "CO2only_5x5x10\TEST"
    "CP_CO2"                = Join-Path $desktopRoot "CO2only_5x5x10\CP_CO2"
    "CP_CO2_binary_hydrate" = Join-Path $desktopRoot "CO2_CP_5x5x10\CP_CO2_binary_hydrate"
}
$basedir = $map[$Run]
$gro = Join-Path $basedir "md.gro"
$xtc = Join-Path $basedir "md.xtc"
$outDir = Join-Path $basedir "analysis_results\vmd_movie_yz\frames_pdb"

if (-not (Test-Path $gro)) { Write-Host "missing $gro"; exit 1 }
if (-not (Test-Path $xtc)) { Write-Host "missing $xtc"; exit 1 }

$gmx = Get-Command gmx -ErrorAction SilentlyContinue
if (-not $gmx) {
    Write-Host "gmx not found in PATH. Install GROMACS or add its bin to PATH."
    exit 1
}

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
Get-ChildItem -Path $outDir -Filter "*.pdb" -ErrorAction SilentlyContinue | Remove-Item -Force

$conf = Join-Path $outDir "conf.pdb"
Write-Host "=== trjconv $Run skip=$Skip -> $outDir ==="

# echo 0 = 选第 0 组（通常为 System）；若 trjconv 询问两次，改为: (echo 0 & echo 0)|
$inner = "echo 0| `"$($gmx.Source)`" trjconv -s `"$gro`" -f `"$xtc`" -o `"$conf`" -sep -skip $Skip"
$p = Start-Process -FilePath "cmd.exe" -ArgumentList @("/c", $inner) -Wait -PassThru -NoNewWindow
if ($p.ExitCode -ne 0) {
    Write-Warning "trjconv exit $($p.ExitCode). Manual: gmx trjconv -s md.gro -f md.xtc -o conf.pdb -sep -skip $Skip"
    exit $p.ExitCode
}

$n = (Get-ChildItem -Path $outDir -Filter "*.pdb").Count
if ($n -lt 1) {
    Write-Warning "No PDB written under $outDir (check trjconv output / group index)."
    exit 2
}
Write-Host "Done. PDB count in frames_pdb: $n"
exit 0
