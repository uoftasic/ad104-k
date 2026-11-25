# Capstone — the placement, and nothing else.
#
# `make scaffold` runs this and overwrites gds/datapath.gds, throwing away your
# routing. Four standard cells in one row, rails abutted, no wires. It also
# writes gds/sky130_fd_sc_hd__tapvpwrvgnd_1.gds, the tap cell on its own, which
# you import into your block in Part 5.
#
# The circuit:      Q  = DFF(CLK, D)
#                   n1 = Q  AND A
#                   n2 = n1 AND B
#                   Y  = BUF(n2)
#
# Cell widths come out of each cell's own FIXED_BBOX property, in units of
# 0.005 um: dfxtp_1 is 1472 (7.36 um), and2_0 is 460 (2.30), buf_1 is 276
# (1.38). Put each cell at the running total and the VGND and VPWR rails line
# up into two continuous strips.
#
# Magic writes the library cells into the GDS by copying their bytes from the
# foundry's own GDS file (the GDS_START and GDS_END properties in each cell's
# .mag file say where they are), so the file holds the foundry's geometry.

proc place {cell inst x} { box ${x}um 0um ${x}um 0um; getcell $cell; identify $inst }

cd results
addpath $env(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/mag

load sky130_fd_sc_hd__tapvpwrvgnd_1
gds write ../gds/sky130_fd_sc_hd__tapvpwrvgnd_1.gds
puts "wrote gds/sky130_fd_sc_hd__tapvpwrvgnd_1.gds"

load datapath -force
place sky130_fd_sc_hd__dfxtp_1 dff0   0.00
place sky130_fd_sc_hd__and2_0  and1   7.36
place sky130_fd_sc_hd__and2_0  and2   9.66
place sky130_fd_sc_hd__buf_1   buf0  11.96

select top cell
gds write ../gds/datapath.gds
puts "wrote gds/datapath.gds"
quit -noprompt
