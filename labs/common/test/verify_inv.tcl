# Test of the shared GDS reader. This is AD104-M's Lab 03 tcl/verify.tcl with
# `addpath ../mag` and `load my_inv` replaced by ad104::read_gds, which is the
# change a K lab's tcl/verify_gds.tcl makes. The test takes the cell from CELL.

source $env(AD104_COMMON)/tcl/read_gds.tcl
set cell $env(CELL)

set out results
cd $out
ad104::read_gds ../gds/my_inv.gds $cell

set fp [open report.txt w]

select top cell
set b [box values]
puts $fp "BBOX $b"

drc euclidean on
drc check ; drc catchup
puts $fp "DRC_FAST [drc list count total]"
drc style drc(full)
drc check ; drc catchup
puts $fp "DRC_FULL [drc list count total]"
foreach v [drc listall why] {
    if {[string index $v 0] ne "\{"} { puts $fp "DRC_WHY $v" }
}

extract do local
extract all
ext2spice lvs
ext2spice -o $cell.lvs.spice

close $fp
puts "verify_inv.tcl finished"
quit -noprompt
