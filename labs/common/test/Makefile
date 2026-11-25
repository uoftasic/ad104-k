# Test of the shared AD104-K checker pieces (labs/common). This folder stands in
# for a lab: its check is AD104-M Lab 03's, reading gds/my_inv.gds through
# tcl/read_gds.tcl, then netgen against Lab 03's schematic, then the plugin's
# layers check, then a verdict from src/kcheck.py.
#
#   make                          every case in test.sh; ends in "kcheck test: N of N passed"
#   make check GDS=v_no_nsdm.gds  one case, run the way a lab's make runs it
#   make clean
#
# The layers check needs the plugin: KMP_PY, or the workspace's copy.

include ../kcheck.mk

GDS  ?= v_base.gds
export CELL ?= my_inv
SCH  := ../../lab-03-draw-an-inverter/spice/my_inv_sch.spice

.PHONY: all test check clean

all: test

test:
	@bash test.sh

check:
	@mkdir -p gds results
	@rm -f gds/my_inv.gds results/lvs.report
	@if [ -f "$(GDS)" ]; then cp "$(GDS)" gds/my_inv.gds; fi
	@echo "== magic: DRC and extract   (gds/my_inv.gds, a copy of $(GDS))"
	$(call ad104_magic,verify_inv.tcl,results/report.txt)
	@echo "== netgen: the layout vs the schematic"
	@$(NETGEN) -batch lvs "results/$(CELL).lvs.spice $(CELL)" "$(SCH) my_inv" \
	   "$(SETUP)" results/lvs.report > results/netgen.log 2>&1 || true
	@echo "== layers: the implants, npc and hvtp against what Magic writes"
	$(call ad104_layers,gds/my_inv.gds,$(CELL))
	@$(PYTHON) check_inv.py $(CELL)

clean:
	@rm -rf gds results
	@echo "cleaned"
