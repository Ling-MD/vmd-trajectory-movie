@echo off
REM 用法：默认按 bmp 序列；可选第三个参数 png
REM   png_to_mp4.bat TEST "C:\...\analysis_results\vmd_movie_yz"
REM 优先 PATH；若无则用 winget 安装的 shim（无需重开终端）
set "FFMPEG="
where ffmpeg >nul 2>nul && set "FFMPEG=ffmpeg"
if not defined FFMPEG if exist "%LocalAppData%\Microsoft\WinGet\Links\ffmpeg.exe" set "FFMPEG=%LocalAppData%\Microsoft\WinGet\Links\ffmpeg.exe"
if not defined FFMPEG if exist "%ProgramFiles%\ffmpeg\bin\ffmpeg.exe" set "FFMPEG=%ProgramFiles%\ffmpeg\bin\ffmpeg.exe"
if not defined FFMPEG if exist "%ProgramFiles%\EVCapture\ffmpeg.exe" set "FFMPEG=%ProgramFiles%\EVCapture\ffmpeg.exe"
if not defined FFMPEG set "FFMPEG=ffmpeg"
"%FFMPEG%" -version >nul 2>&1
if errorlevel 1 (
  echo ffmpeg not found. Install: winget install Gyan.FFmpeg  then reopen this terminal.
  exit /b 1
)

set NAME=%~1
set DIR=%~2
set EXT=%~3
if "%DIR%"=="" (
  echo Usage: png_to_mp4.bat RUN_NAME folder [bmp^|png]
  exit /b 1
)
if "%EXT%"=="" set EXT=bmp
"%FFMPEG%" -y -framerate 12 -i "%DIR%\%NAME%_%%06d.%EXT%" -c:v libx264 -pix_fmt yuv420p "%DIR%\%NAME%_yz.mp4"
