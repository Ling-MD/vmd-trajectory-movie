================================================================================
  VMD：YZ 平面模拟视频（脚本默认放在桌面）
================================================================================

说明：VMD 终端里出现 “Info) Using plugin xtc …” 是正常提示，不是报错。
若 md.xtc 很大，整段载入内存可能很慢或占满内存，请改用下方「单帧 PDB 流程」。

推荐目录（当前文件夹）
  C:\Users\dell\Desktop\vmd
  内含：render_yz_movie.tcl、run_three_movies.ps1、extract_trj_frames.ps1、render_yz_from_pdb_frames.tcl、run_three_movies_from_frames.ps1、png_to_mp4.bat、本说明

数据与输出（均在桌面树下）
  • CO2only： C:\Users\dell\Desktop\CO2only_5x5x10\TEST 或 \CP_CO2
  • 二元体系： C:\Users\dell\Desktop\CO2_CP_5x5x10\CP_CO2_binary_hydrate
  • 图像序列输出： 各体系目录下 analysis_results\vmd_movie_yz\（默认 *.bmp，可用 png_to_mp4 打成 mp4）

修改桌面路径：编辑 render_yz_movie.tcl 顶部变量 DESKTOP_ROOT（默认 C:/Users/dell/Desktop）

--------------------------------------------------------------------------------
手动跑一次
--------------------------------------------------------------------------------

  cd /d C:\Users\dell\Desktop\vmd

  "C:\Program Files\VMD\vmd.exe" -dispdev OpenGL -size 1600 1200 ^
    -e render_yz_movie.tcl -args CP_CO2

--------------------------------------------------------------------------------
三套依次跑
--------------------------------------------------------------------------------

  cd /d C:\Users\dell\Desktop\vmd
  powershell -ExecutionPolicy Bypass -File .\run_three_movies.ps1

--------------------------------------------------------------------------------
大轨迹：先导出单帧 PDB，再渲染 PNG（需 PATH 中有 gmx）
--------------------------------------------------------------------------------

  cd /d C:\Users\dell\Desktop\vmd
  powershell -ExecutionPolicy Bypass -File .\run_three_movies_from_frames.ps1
  REM 步长与原先 STRIDE 对齐可调： -Skip 50

  单体系示例：
  powershell -ExecutionPolicy Bypass -File .\extract_trj_frames.ps1 -Run CP_CO2_binary_hydrate -Skip 25
  vmd -dispdev OpenGL -size 1600 1200 -e render_yz_from_pdb_frames.tcl -args CP_CO2_binary_hydrate

  PDB 输出目录：各体系 analysis_results\vmd_movie_yz\frames_pdb\

--------------------------------------------------------------------------------
PNG → MP4（ffmpeg）
--------------------------------------------------------------------------------

  png_to_mp4.bat TEST "C:\Users\dell\Desktop\CO2only_5x5x10\TEST\analysis_results\vmd_movie_yz"
  （若为旧版 png 序列，第三个参数写 png： png_to_mp4.bat TEST "同上路径" png）

--------------------------------------------------------------------------------
可调参数（render_yz_movie.tcl）
--------------------------------------------------------------------------------

  DESKTOP_ROOT、STRIDE、WIDTH、HEIGHT、SCALE_VIEW
