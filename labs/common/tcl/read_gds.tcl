# The GDS reader that every AD104-K check uses.
#
# A lab's Magic script sources it from the lab folder, before it changes into
# results/. make passes this folder in AD104_COMMON (labs/common/kcheck.mk):
#
#     source $env(AD104_COMMON)/tcl/read_gds.tcl
#     cd results
#     ad104::read_gds ../gds/my_inv.gds my_inv
#
# ad104::read_gds takes the place of AD104-M's `addpath ../mag; load my_inv`. It
# reads the file as KLayout saved it with a plain `gds read`, which keeps the
# hierarchy and the foundry cells' own geometry, then loads the cell and selects
# it. Before the read it sets `gds flatglob` for the device cells of the
# klayout-magic-pcells plugin, so they are flattened into the cell that places
# them; in a file with no such cells it changes nothing. A file that a script
# wrote in KLayout's batch mode names those cells <device>__kmp_<hash>
# (sky130_fd_pr__nfet_01v8__kmp_851af8de); a file saved with File > Save in
# KLayout's GUI names them after the device alone (sky130_fd_pr__nfet_01v8, then
# sky130_fd_pr__nfet_01v8$1 for a second variant). Kept as cells, the GUI's names
# give Magic a subcircuit named like its own transistor's model, and netgen
# fails on it. No lab places a foundry cell whose name starts sky130_fd_pr__.
#
# It first deletes the cell's netlists and .ext file from an earlier run in the
# current folder (results/), so a run that extracts nothing can't leave the old
# netlist for netgen. When the file is missing, has no cell of that name, or
# holds nothing Magic reads in that cell, it writes the reason to gds_error.txt
# in the current folder, prints it, and quits without writing a report, so make
# stops and prints that reason. The tests for a missing or empty cell are the
# ones the plugin's own Magic jobs make (kmp_job_load in kmp_job_common.tcl).

namespace eval ad104 {}

proc ad104::gds_fail {msg} {
    set fp [open gds_error.txt w]
    puts $fp $msg
    close $fp
    puts "AD104 GDS ERROR: $msg"
    quit -noprompt
}

proc ad104::read_gds {path cell} {
    file delete -force gds_error.txt $cell.lvs.spice $cell.pex.spice $cell.ext
    # The path as the student sees it from the lab folder.
    set shown [regsub {^\.\./} $path {}]
    if {![file exists $path]} {
        ad104::gds_fail "There is no file $shown. Save your layout under that name in KLayout\n(File > Save), then run make again."
    }
    gds flatglob *__kmp_*
    gds flatglob sky130_fd_pr__*
    gds read $path
    # For a name it did not read, load would make a new, empty cell.
    if {[lsearch -exact [cellname list allcells] $cell] < 0} {
        set tops {}
        foreach c [cellname list topcells] {
            if {$c ne "(UNNAMED)"} { lappend tops $c }
        }
        ad104::gds_fail "$shown has no cell named $cell. Its top cells are: [join $tops {, }].\nThe check grades the cell named $cell, so keep that name for the cell you draw in."
    }
    load $cell
    select top cell
    # A cell with nothing in it has the box 0 0 1 1; look inside a box that
    # small before calling it empty.
    set b [box values]
    if {[lindex $b 2] - [lindex $b 0] <= 1 && [lindex $b 3] - [lindex $b 1] <= 1} {
        select area
        set n 0
        foreach part [what -list] { incr n [llength $part] }
        select clear
        select top cell
        if {$n == 0} {
            ad104::gds_fail "Magic reads nothing in $cell from $shown: none of the cell's shapes is on a\nlayer Magic reads. Check that you saved the layout you drew."
        }
    }
}
