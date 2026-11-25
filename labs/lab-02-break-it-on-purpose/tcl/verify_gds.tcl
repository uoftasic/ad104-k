# Lab 02 — DRC and extract all five cells, from the GDS files you save in
# KLayout. Run by `make`.
#
# This is AD104-M's tcl/verify.tcl with `addpath ../mag` and `load $cell`
# replaced by the shared GDS reader (labs/common/tcl/read_gds.tcl), so the
# report has the same lines and src/check.py reads it unchanged. It reads all
# five files before it opens the report, so a missing or unreadable file stops
# the check before any report is written, and make prints the reader's reason.
source $env(AD104_COMMON)/tcl/read_gds.tcl
set cells {drc_01 drc_02 drc_03 drc_04 drc_05}
set out results
cd $out
foreach cell $cells {
    ad104::read_gds ../gds/$cell.gds $cell
}
set fp [open report.txt w]
drc euclidean on
foreach cell $cells {
    load $cell
    select top cell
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
}
close $fp
puts "verify_gds.tcl finished"
quit -noprompt
