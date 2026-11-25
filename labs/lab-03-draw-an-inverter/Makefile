# AD104-K Lab 03 - draw a CMOS inverter
#
# Grades the GDS file you save from KLayout with the programs AD104-M uses:
# Magic reads gds/my_inv.gds and runs DRC and extraction, netgen compares the
# netlist with the schematic, and the klayout-magic-pcells plugin's
# generated-layers check compares the implants, npc and hvtp you drew with what
# Magic writes for the same transistors. The shared pieces are in labs/common.
#
#   make            check YOUR cell: DRC, extract, LVS, layers, and a verdict  (~2 s)
#   make scaffold   throw your cell away and start again from the frame
#   make ref        rebuild solutions/inv_ref.gds from src/build_inv_ref.py
#   make refcheck   run the same checks against the reference cell
#   make clean      delete results/

include ../common/kcheck.mk

KLAYOUT ?= klayout

.PHONY: all check scaffold ref refcheck clean

all: check

results:
	@mkdir -p results

# The check runs again whenever you save gds/my_inv.gds. A missing file goes
# to the GDS reader, which says what to do.
results/report.txt: $(wildcard gds/my_inv.gds) tcl/verify_gds.tcl | results
	@echo "== magic: DRC and extract   (gds/my_inv.gds)"
	$(call ad104_magic,tcl/verify_gds.tcl,$@)

results/lvs.report: results/report.txt spice/my_inv_sch.spice
	@echo "== netgen: your layout vs the schematic"
	@$(NETGEN) -batch lvs "results/my_inv.lvs.spice my_inv" \
	   "spice/my_inv_sch.spice my_inv" "$(SETUP)" $@ > results/netgen.log 2>&1 || true
	@test -f $@ || { echo "   netgen wrote no report. Read results/netgen.log"; exit 1; }

check: results/lvs.report
	@echo "== layers: your implants, npc and hvtp against what Magic writes"
	$(call ad104_layers,gds/my_inv.gds,my_inv)
	@$(PYTHON) src/check.py

scaffold: | results
	@mkdir -p gds
	@rm -f gds/my_inv.gds
	@$(MAGIC) -dnull -noconsole -rcfile $(MAGICRC) tcl/frame.tcl > results/frame.log 2>&1 || true
	@test -f gds/my_inv.gds || { echo "frame.tcl failed - read results/frame.log"; exit 1; }
	@echo "gds/my_inv.gds reset to the empty frame"

ref: | results
	@rm -f solutions/inv_ref.gds
	@$(KLAYOUT) -b -r src/build_inv_ref.py > results/ref.log 2>&1 || true
	@test -f solutions/inv_ref.gds || { echo "build_inv_ref.py failed - read results/ref.log"; exit 1; }
	@echo "wrote solutions/inv_ref.gds"

refcheck: export AD104_CELL = inv_ref
refcheck: | results
	@echo "== the reference cell, not yours"
	$(call ad104_magic,tcl/verify_gds.tcl,results/report_ref.txt,results/magic_ref.log)
	@$(NETGEN) -batch lvs "results/inv_ref.lvs.spice inv_ref" \
	   "spice/my_inv_sch.spice my_inv" "$(SETUP)" results/lvs_ref.report > results/netgen_ref.log 2>&1 || true
	$(call ad104_layers,solutions/inv_ref.gds,inv_ref)
	@$(PYTHON) src/check.py --cell inv_ref

clean:
	@rm -rf results && mkdir -p results && touch results/.gitkeep
	@echo "cleaned"
