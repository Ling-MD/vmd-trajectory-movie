# VMD：YZ 平面主视图 + 分子类型分色 + PNG 序列
#
# “Info) Using plugin xtc” 为正常提示。轨迹极大时请改用 run_three_movies_from_frames.ps1。
#
# 工作目录建议：C:/Users/dell/Desktop/vmd （与本脚本放同一目录即可）
#
# ① 改 RUN / STRIDE / SCALE_VIEW / DESKTOP_ROOT；或：
#    vmd -dispdev OpenGL -size 1600 1200 -e render_yz_movie.tcl -args CP_CO2
#
# ② 合成 mp4：png_to_mp4.bat（路径均在桌面树下）

# Data root: parent folder that contains CO2only_5x5x10 / CO2_CP_5x5x10.
# Set env DATA_ROOT before running, e.g.  set DATA_ROOT=C:/path/to/Desktop
if {![info exists env(DATA_ROOT)] || [string length [string trim $env(DATA_ROOT)]] == 0} {
    puts stderr "Set DATA_ROOT to the folder containing your simulation directories."
    puts stderr "Example (PowerShell):  `$env:DATA_ROOT='C:/Users/you/Desktop'"
    exit 1
}
set DESKTOP_ROOT [file normalize [string trim $env(DATA_ROOT)]]

set RUN "TEST"
set STRIDE 25
set WIDTH 1600
set HEIGHT 1200
set SCALE_VIEW 1.5
set OUT_SUBDIR "analysis_results/vmd_movie_yz"

if {[info exists argv] && [llength $argv] >= 1} {
    set RUN [lindex $argv 0]
}

array set ROOTS {}
set ROOTS(TEST)                  [file join $DESKTOP_ROOT CO2only_5x5x10 TEST]
set ROOTS(CP_CO2)                [file join $DESKTOP_ROOT CO2only_5x5x10 CP_CO2]
set ROOTS(CP_CO2_binary_hydrate) [file join $DESKTOP_ROOT CO2_CP_5x5x10 CP_CO2_binary_hydrate]

if {![info exists ROOTS($RUN)]} {
    puts stderr "Unknown RUN=$RUN ; choose TEST CP_CO2 CP_CO2_binary_hydrate"
    exit 1
}

set basedir [file normalize $ROOTS($RUN)]
set gro [file join $basedir md.gro]
set xtc [file join $basedir md.xtc]
set outdir [file join $basedir $OUT_SUBDIR]

if {![file exists $gro]} { puts stderr "missing $gro"; exit 1 }
if {![file exists $xtc]} { puts stderr "missing $xtc"; exit 1 }
file mkdir $outdir

puts "=== VMD YZ movie: DESKTOP_ROOT=$DESKTOP_ROOT RUN=$RUN stride=$STRIDE scale=$SCALE_VIEW ==="
puts $outdir

color Display Background white
# 高对比：水=饱和蓝，CO2=亮橙（整块同色，不用 Element 以免 C/O 发灰难辨）
color change rgb 3 0.06 0.38 1.00
color change rgb 1 1.00 0.42 0.08
# CP（若有）：紫红，与水蓝/CO2 橙区分
color change rgb 4 0.62 0.08 0.72

mol new $gro type gro waitfor all
mol addfile $xtc waitfor all

set nf [molinfo top get numframes]
puts stderr "Trajectory frames (numframes) = $nf"
if {$nf < 1} {
    puts stderr "No trajectory frames: folder may exist but no PNGs will be written. Check md.xtc (non-empty, matches md.gro)."
    exit 2
}
while {[molinfo top get numreps] > 0} { mol delrep 0 top }

mol representation VDW 0.30 12.0
mol selection {resname SOL and name OW}
mol color ColorID 3
mol material Opaque
mol addrep top

mol representation Licorice 0.26 12.0 12.0
mol selection {resname CO2}
mol color ColorID 1
mol material Opaque
mol addrep top

set _cp [atomselect top {resname CP}]
if {[$_cp num] > 0} {
    mol representation Licorice 0.28 14.0 14.0
    mol selection {resname CP}
    mol color ColorID 4
    mol material Opaque
    mol addrep top
}
$_cp delete

display projection Orthographic
display depthcue off
display shadows off
axes location Off
display resize $WIDTH $HEIGHT

animate goto 0
display update

display resetview
rotate x by -90
scale by $SCALE_VIEW

proc bmp_written_ok {path minbytes} {
    expr {[file exists $path] && [file size $path] >= $minbytes}
}
proc save_frame_bmp {fname {minbytes 50000}} {
    render snapshot $fname
    if {[bmp_written_ok $fname $minbytes]} { return 1 }
    puts stderr "snapshot failed; TachyonInternal -> $fname"
    render TachyonInternal $fname
    if {[bmp_written_ok $fname $minbytes]} { return 1 }
    puts stderr "ERROR: bad output $fname size=[expr {[file exists $fname]?[file size $fname]:0}]"
    return 0
}

set minbmp 50000
set nout 0
for {set f 0} {$f < $nf} {incr f $STRIDE} {
    animate goto $f
    display update
    update idletasks
    # Windows 上部分 VMD 不识 .png；直接写 .bmp
    set fname [file nativename [file join $outdir [format "%s_%06d.bmp" $RUN $nout]]]
    if {![save_frame_bmp $fname $minbmp]} {
        puts stderr "FATAL at trajectory frame $f -> output index $nout"
        exit 3
    }
    incr nout
}

puts "Wrote $nout frames -> $outdir"
puts "ffmpeg -y -framerate 12 -i \"$outdir/${RUN}_%06d.bmp\" -c:v libx264 -pix_fmt yuv420p \"$outdir/${RUN}_yz.mp4\""
quit
