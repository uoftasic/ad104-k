# Lab 05 - write the foundry's inverter as gds/sky130_fd_sc_hd__inv_1.gds.
#
# Run once, from the lab folder, to make the file the lab ships:
#
#   magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc tcl/inv1_gds.tcl
#
# It loads the PDK's own sky130_fd_sc_hd__inv_1.mag and writes it as GDS, the
# file you open in KLayout and extract from its Magic menu in Parts 2 and 3. The
# checker (tcl/pex.tcl) extracts the same .mag.
addpath $env(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/mag
load sky130_fd_sc_hd__inv_1
select top cell
gds write gds/sky130_fd_sc_hd__inv_1.gds
puts "wrote gds/sky130_fd_sc_hd__inv_1.gds"
quit -noprompt
