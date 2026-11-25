# Lab 03 — check whatever is in gds/my_inv.gds right now.
#
# Magic reads the file you saved in KLayout, runs DRC under both rule sets,
# extracts it, and writes a SPICE netlist for netgen. Nothing here modifies
# your layout. make passes the folder of the shared GDS reader in AD104_COMMON
# (labs/common/kcheck.mk).
#
# The same script checks the reference for `make refcheck`, with AD104_CELL=inv_ref:
# it then reads solutions/inv_ref.gds and writes report_ref.txt.

source $env(AD104_COMMON)/tcl/read_gds.tcl
set cell [expr {[info exists env(AD104_CELL)] ? $env(AD104_CELL) : "my_inv"}]
if {$cell eq "my_inv"} {
    set gds ../gds/my_inv.gds
    set report report.txt
} else {
    set gds ../solutions/$cell.gds
    set report report_ref.txt
}

set out results
cd $out
ad104::read_gds $gds $cell

set fp [open $report w]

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

# and again with every parasitic capacitance kept, for Lab 05
ext2spice cthresh 0
ext2spice -o $cell.pex.spice

close $fp
puts "verify_gds.tcl finished"
quit -noprompt
