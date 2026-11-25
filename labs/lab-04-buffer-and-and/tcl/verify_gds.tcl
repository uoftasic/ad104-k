# Lab 04 - DRC, extract and PEX-extract one block, as KLayout saved it.
#
# make runs Magic once per GDS file (gds/my_buf.gds, gds/my_and2.gds), because
# both files hold a my_inv and one Magic can't read two cells of the same name.
# Each run writes its own report, results/report-<cell>.txt, and make joins them
# into results/report.txt for src/check.py.
#
#   AD104_CELL     the block (my_buf, my_and2, or buf_ref, and_ref for refcheck)
#   AD104_GDS      its file, from results/ (default ../gds/<cell>.gds)
#   AD104_REPORT   the report, in results/ (default report-<cell>.txt)
#
# This is AD104-M's tcl/verify.tcl for one cell, with `addpath ../mag` and
# `load` replaced by the course's GDS reader (labs/common/tcl/read_gds.tcl).
set cell $env(AD104_CELL)
set gds ../gds/$cell.gds
if {[info exists env(AD104_GDS)]} { set gds $env(AD104_GDS) }
set report report-$cell.txt
if {[info exists env(AD104_REPORT)]} { set report $env(AD104_REPORT) }

source $env(AD104_COMMON)/tcl/read_gds.tcl
cd results
ad104::read_gds $gds $cell

set fp [open $report w]
drc euclidean on
drc style drc(fast)
drc check ; drc catchup
puts $fp "$cell FAST [drc list count total]"
drc style drc(full)
drc check ; drc catchup
puts $fp "$cell FULL [drc list count total]"
foreach v [drc listall why] {
    if {[string index $v 0] ne "\{"} { puts $fp "$cell WHY $v" }
}
extract do local
extract all
ext2spice lvs
ext2spice -o $cell.lvs.spice
ext2spice cthresh 0
ext2spice -o $cell.pex.spice
ext2spice cthresh infinite
close $fp
puts "verify_gds.tcl finished"
quit -noprompt
