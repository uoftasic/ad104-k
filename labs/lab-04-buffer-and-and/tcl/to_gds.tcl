# Lab 04 - write Magic's cells as the GDS files you open in KLayout.
#
# `make scaffold` and `make ref` run this after tcl/scaffold.tcl or
# tcl/compose.tcl. It reads the .mag files in AD104_MAG (results/mag) and, for
# each pair "cell file" in AD104_TO_GDS, loads the cell and writes it with
# everything it places to that file. So gds/my_buf.gds holds my_buf and its
# my_inv, and gds/my_and2.gds holds my_and2, my_nand2 and my_inv: each file
# stands alone. Magic writes the layers it generates as it does for any GDS it
# writes: the implants, the contact cuts, and a box on the matching .pin layer
# under each port's text.
set dir mag
if {[info exists env(AD104_MAG)]} { set dir $env(AD104_MAG) }
cd $dir
addpath .

foreach {cell file} $env(AD104_TO_GDS) {
    load $cell
    select top cell
    gds write $file
    puts "wrote $file"
}
quit -noprompt
