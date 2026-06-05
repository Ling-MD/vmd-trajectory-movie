# VMD：从单帧 PDB 序列渲染 YZ 视图 PNG（适合超大 md.xtc，避免整段轨迹载入内存）
#
# 前置：先在同一体系目录下运行 extract_trj_frames.ps1，生成
#   <basedir>/analysis_results/vmd_movie_yz/frames_pdb/*.pdb
#
# 用法：
#   vmd -dispdev OpenGL -size 1600 1200 -e render_yz_from_pdb_frames.tcl -args CP_CO2_binary_hydrate
#
# 可选环境变量：DESKTOP_ROOT、VMD_FRAMES_DIR（若指定则直接当作 PDB 所在文件夹）

if {![info exists env(DATA_ROOT)] || [string length [string trim $env(DATA_ROOT)]] == 0} {
    puts stderr "Set DATA_ROOT to the folder containing your simulation directories."
    exit 1
}
set DESKTOP_ROOT [file normalize [string trim $env(DATA_ROOT)]]

set RUN "TEST"
set WIDTH 1600
set HEIGHT 1200
set SCALE_VIEW 1.5
set OUT_SUBDIR "analysis_results/vmd_movie_yz"
set FRAMES_SUBDIR "frames_pdb"

if {[info exists argv] && [llength $argv] >= 1} {
    set RUN [lindex $argv 0]
}

array set ROOTS {}
set ROOTS(TEST)                  [file join $DESKTOP_ROOT CO2only_5x5x10 TEST]
set ROOTS(CP_CO2)                [file join $DESKTOP_ROOT CO2only_5x5x10 CP_CO2]
set ROOTS(CP_CO2_binary_hydrate) [file join $DESKTOP_ROOT CO2_CP_5x5x10 CP_CO2_binary_hydrate]

if {![info exists ROOTS($RUN)]} {
    puts stderr "Unknown RUN=$RUN"
    exit 1
}

set basedir [file normalize $ROOTS($RUN)]
set outdir [file join $basedir $OUT_SUBDIR]

if {[info exists env(VMD_FRAMES_DIR)] && [string length [string trim $env(VMD_FRAMES_DIR)]] > 0} {
    set frdir [file normalize [string trim $env(VMD_FRAMES_DIR)]]
} else {
    set frdir [file join $basedir $OUT_SUBDIR $FRAMES_SUBDIR]
}

if {![file isdirectory $frdir]} {
    puts stderr "missing frames dir: $frdir (run extract_trj_frames.ps1 first)"
    exit 1
}

set pdbs [glob -nocomplain [file join $frdir *.pdb]]
if {[llength $pdbs] < 1} {
    puts stderr "no PDB in $frdir"
    exit 1
}

proc pdb_frame_num {p} {
    set t [file rootname [file tail $p]]
    if {![regexp {(\d+)$} $t _ n]} { return -1 }
    return $n
}

proc compare_pdb_frame {a b} {
    return [expr {[pdb_frame_num $a] - [pdb_frame_num $b]}]
}
set pdbs [lsort -command compare_pdb_frame $pdbs]

puts stderr "=== VMD YZ from PDB frames: RUN=$RUN n=[llength $pdbs] frdir=$frdir ==="
file mkdir $outdir

color Display Background white
color change rgb 3 0.06 0.38 1.00
color change rgb 1 1.00 0.42 0.08
color change rgb 4 0.62 0.08 0.72

display projection Orthographic
display depthcue off
display shadows off
axes location Off
display resize $WIDTH $HEIGHT

# 合理 bmp（1600x1200）至少数万字节；过小视为写入失败
proc bmp_written_ok {path minbytes} {
    expr {[file exists $path] && [file size $path] >= $minbytes}
}

proc save_frame_bmp {fname {minbytes 50000}} {
    render snapshot $fname
    if {[bmp_written_ok $fname $minbytes]} { return 1 }
    puts stderr "snapshot failed or too small ([file exists $fname]?[file size $fname]:0 bytes); TachyonInternal -> $fname"
    render TachyonInternal $fname
    if {[bmp_written_ok $fname $minbytes]} { return 1 }
    puts stderr "ERROR still bad: $fname size=[expr {[file exists $fname]?[file size $fname]:0}]"
    return 0
}

proc setup_reps {} {
    while {[molinfo top get numreps] > 0} { mol delrep 0 top }
    mol representation VDW 0.30 12.0
    mol selection {resname SOL and name OW}
    # ColorID 必须带编号：单独写 ColorID 会触发 Incorrect atom color method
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
}

set nout 0
set minbmp 50000
foreach pdb $pdbs {
    mol new $pdb type pdb waitfor all
    setup_reps
    display update
    display resetview
    rotate x by -90
    scale by $SCALE_VIEW
    display update
    update idletasks

    set fname [file nativename [file join $outdir [format "%s_%06d.bmp" $RUN $nout]]]
    if {![save_frame_bmp $fname $minbmp]} {
        puts stderr "FATAL: frame $nout could not be rendered."
        exit 3
    }

    mol delete top
    incr nout
}

puts stderr "Wrote $nout frames -> $outdir"
puts stderr "ffmpeg -y -framerate 12 -i \"$outdir/${RUN}_%06d.bmp\" -c:v libx264 -pix_fmt yuv420p \"$outdir/${RUN}_yz.mp4\""
quit
