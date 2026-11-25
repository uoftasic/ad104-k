# Lab 04 - check the generated inverter, for `make gen`.
#
# Reads gds/my_inv_gen.gds as KLayout saved it. The transistors are PCells of
# the klayout-magic-pcells plugin, each saved as a cell of its own whose name
# ends in __kmp_ and a code made from its parameters. The course's GDS reader
# sets `gds flatglob *__kmp_*`, so Magic flattens them into my_inv_gen and
# never needs their names. DRC under both rule sets, then extraction. Nothing
# here modifies your layout.
#
#   AD104_CELL   the cell (default my_inv_gen; inv_gen_ref for refcheck)
#   AD104_GDS    its file, from results/ (default ../gds/my_inv_gen.gds)
#
# This is AD104-M's tcl/verify_gen.tcl with `addpath ../mag` and `load`
# replaced by the course's GDS reader (labs/common/tcl/read_gds.tcl).
set cell my_inv_gen
if {[info exists env(AD104_CELL)]} { set cell $env(AD104_CELL) }
set gds ../gds/my_inv_gen.gds
if {[info exists env(AD104_GDS)]} { set gds $env(AD104_GDS) }

source $env(AD104_COMMON)/tcl/read_gds.tcl
cd results
ad104::read_gds $gds $cell

set fp [open gen_report.txt w]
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
close $fp
puts "verify_gen_gds.tcl finished"
quit -noprompt
