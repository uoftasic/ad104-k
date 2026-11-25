# AD104-K Lab 02 - read a DRC error and fix it
#
#   make            DRC and LVS all five cells and print a verdict   (~4 s)
#   make reset      throw your fixes away and rebuild the five broken cells
#   make solutions  write the answer key into solutions/
#   make clean      delete results/
#
# You open, check and fix the cells in KLayout yourself
# (klayout -e -n sky130A gds/drc_02.gds &). This Makefile only checks the GDS
# files you save, with Magic and netgen, and prints a verdict.

include ../common/kcheck.mk

CELLS := drc_01 drc_02 drc_03 drc_04 drc_05

.PHONY: all check reset solutions clean

all: check

results:
	@mkdir -p results

results/report.txt: $(wildcard gds/*.gds) tcl/verify_gds.tcl | results
	@echo "== magic: DRC and extract, all five cells"
	$(call ad104_magic,tcl/verify_gds.tcl,$@)

results/lvs.done: results/report.txt spice/inv_sch.spice
	@echo "== netgen: is each one still an inverter?"
	@for c in $(CELLS); do \
	  $(NETGEN) -batch lvs "results/$$c.lvs.spice $$c" \
	    "spice/inv_sch.spice my_inv" "$(SETUP)" results/$$c.lvs.report \
	    > results/netgen_$$c.log 2>&1 || true; \
	done
	@touch $@

check: results/lvs.done
	@$(PYTHON) src/check.py

# Magic draws the cells from tcl/make_broken.tcl (or make_fixed.tcl) into a folder
# under results/, and tcl/to_gds.tcl writes each one as a GDS file.
reset:
	@rm -rf results/mag && mkdir -p results/mag gds
	@rm -f gds/drc_0*.gds
	@AD104_MAG=results/mag $(MAGIC) -dnull -noconsole -rcfile $(MAGICRC) tcl/make_broken.tcl > results/reset.log 2>&1 || true
	@AD104_MAG=results/mag AD104_GDS=$(CURDIR)/gds $(MAGIC) -dnull -noconsole -rcfile $(MAGICRC) tcl/to_gds.tcl >> results/reset.log 2>&1 || true
	@ls $(CELLS:%=gds/%.gds) >/dev/null 2>&1 || { echo "reset failed - read results/reset.log"; exit 1; }
	@echo "five broken cells rebuilt in gds/"

solutions:
	@rm -rf results/solutions && mkdir -p results/solutions solutions
	@rm -f solutions/drc_0*.gds
	@AD104_MAG=results/solutions $(MAGIC) -dnull -noconsole -rcfile $(MAGICRC) tcl/make_fixed.tcl > results/solutions.log 2>&1 || true
	@AD104_MAG=results/solutions AD104_GDS=$(CURDIR)/solutions $(MAGIC) -dnull -noconsole -rcfile $(MAGICRC) tcl/to_gds.tcl >> results/solutions.log 2>&1 || true
	@ls $(CELLS:%=solutions/%.gds) >/dev/null 2>&1 || { echo "failed - read results/solutions.log"; exit 1; }
	@echo "wrote solutions/drc_0*.gds"

clean:
	@rm -rf results && mkdir -p results && touch results/.gitkeep
	@echo "cleaned"
