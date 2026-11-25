# Lab 02 - write Magic's five cells as the GDS files you open in KLayout.
#
# `make reset` and `make solutions` run this after tcl/make_broken.tcl or
# tcl/make_fixed.tcl. It loads drc_01 to drc_05 from the folder in AD104_MAG
# and writes each one as AD104_GDS/<cell>.gds. Magic writes the layers it
# generates, as it does for any GDS it writes: the implants, the contact cuts,
# and a box on the matching .pin layer under each port's text.
set dir mag
if {[info exists env(AD104_MAG)]} { set dir $env(AD104_MAG) }
set gds $env(AD104_GDS)
cd $dir
foreach cell {drc_01 drc_02 drc_03 drc_04 drc_05} {
    load $cell
    select top cell
    gds write $gds/$cell.gds
    puts "wrote $cell.gds"
}
quit -noprompt
