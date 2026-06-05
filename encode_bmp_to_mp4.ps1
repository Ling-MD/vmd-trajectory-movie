# 将 vmd_movie_yz 下 RUN_*.bmp 打成 mp4（不依赖 %06d 连续，用 concat 列表，兼容 EVCapture 等老 ffmpeg）
param(
    [Parameter(Mandatory = $true)][string]$Run,
    [Parameter(Mandatory = $true)][string]$FrameDir,
    [int]$Fps = 12
)
$ErrorActionPreference = "Stop"
$ff = $null
foreach ($c in @(
        (Get-Command ffmpeg -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source),
        "$env:LOCALAPPDATA\Microsoft\WinGet\Links\ffmpeg.exe",
        "${env:ProgramFiles}\ffmpeg\bin\ffmpeg.exe",
        "${env:ProgramFiles}\EVCapture\ffmpeg.exe"
    )) {
    if ($c -and (Test-Path $c)) { $ff = $c; break }
}
if (-not $ff) { throw "ffmpeg not found" }

$list = Join-Path $FrameDir "concat_ffmpeg.txt"
$lines = @("ffconcat version 1.0")
$dur = 1.0 / $Fps
$bmps = @(Get-ChildItem -LiteralPath $FrameDir -Filter "${Run}_*.bmp" | Sort-Object Name)
$i = 0
foreach ($b in $bmps) {
    $abs = ($b.FullName -replace '\\', '/')
    $lines += "file '$abs'"
    $i++
    if ($i -lt $bmps.Count) { $lines += "duration $dur" }
}
$lines | Set-Content -Encoding ascii -LiteralPath $list
$out = Join-Path $FrameDir "${Run}_yz.mp4"
# 各帧 bmp 高度可能略有差异或为奇数；缩放到偶数宽高以满足 yuv420p / libx264
$vf = "scale=trunc(iw/2)*2:trunc(ih/2)*2"
& $ff -y -f concat -safe 0 -i $list -vf $vf -c:v libx264 -pix_fmt yuv420p -movflags +faststart $out
if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed $LASTEXITCODE" }
Write-Host "Wrote $out"
