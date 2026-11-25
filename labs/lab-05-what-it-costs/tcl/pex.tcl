# Lab 05 - extract both inverters twice: once for the devices, once with
# every parasitic capacitance kept.
#
# `ext2spice cthresh 0` is the whole lab. Without it Magic throws away the
# small coupling capacitances and the two netlists come out looking almost
# identical, which is the wrong lesson.
#
# "Yours" is gds/my_inv.gds, read the way KLayout saved it with the course's
# GDS reader (labs/common/tcl/read_gds.tcl). The foundry's inv_1 is the PDK's
# own .mag. Each cell's outline goes into results/geom.txt in microns: its
# FIXED_BBOX where it has one (inv_1), otherwise the box round all its shapes.
#
#   AD104_CELL   the cell in gds/my_inv.gds (default my_inv)

set mine my_inv
if {[info exists env(AD104_CELL)]} { set mine $env(AD104_CELL) }

source $env(AD104_COMMON)/tcl/read_gds.tcl
cd results
ad104::read_gds ../gds/my_inv.gds $mine
set fp [open geom.txt w]

foreach cell [list $mine sky130_fd_sc_hd__inv_1] {
    if {$cell ne $mine} {
        addpath $env(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/mag
        load $cell
        select top cell
    }
    set fb [property FIXED_BBOX]
    if {$fb eq ""} {
        set fb [box values]
    }
    # Magic's units in microns; a GDS read can rescale them.
    set s [cif scale out]
    set um {}
    foreach v [lrange $fb 0 3] { lappend um [format %.4f [expr {$v * $s}]] }
    puts $fp "$cell BBOX_UM [join $um { }]"
    extract do local
    extract all
    ext2spice lvs
    ext2spice cthresh 0
    ext2spice -o $cell.pex.spice
}
close $fp
puts "pex.tcl finished"
quit -noprompt
