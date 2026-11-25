# Lab 01 - write the foundry's inverter as gds/sky130_fd_sc_hd__inv_1.gds, the
# file you open in KLayout.
#
# The package ships the file, so nobody needs to run this. To write it again,
# from this folder:
#
#   magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc tcl/inv1_gds.tcl
#
# Magic writes a library cell by copying the foundry's own GDS bytes for it (the
# GDS_START and GDS_END properties in the cell's .mag file say where they are),
# so the file holds the cell exactly as the foundry drew it, with the one top
# cell sky130_fd_sc_hd__inv_1.

set cell sky130_fd_sc_hd__inv_1
set here [pwd]
addpath $env(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/mag
load $cell
gds write $here/gds/$cell.gds
puts "wrote gds/$cell.gds"
quit -noprompt
