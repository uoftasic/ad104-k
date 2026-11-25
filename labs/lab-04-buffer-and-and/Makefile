# AD104-K Lab 04 - a buffer and an AND gate, out of cells you drew
#
#   make           DRC + LVS both blocks, then simulate the AND    (~15 s)
#   make layout    just the DRC and LVS part
#   make gen       DRC + LVS + layers check of the generated inverter,
#                  gds/my_inv_gen.gds
#   make scaffold  throw your work away: gds/my_buf.gds and gds/my_and2.gds
#                  back to two placed cells each
#   make cells     rebuild the two leaf cells in results/mag/ (make scaffold
#                  runs it first)
#   make ref       build the reference blocks and the reference generated
#                  inverter in solutions/
#   make refcheck  run every check against the references
#   make clean     delete results/
#
# You open the blocks yourself in KLayout, from this folder:
#   klayout -e -n sky130A gds/my_and2.gds &
#
# Magic and netgen grade the GDS files KLayout saves, with the shared pieces in
# ../common (README.md there).

include ../common/kcheck.mk

NGSPICE ?= ngspice
KLAYOUT ?= klayout
MAGICB  := $(MAGIC) -dnull -noconsole -rcfile $(MAGICRC)
# Magic's own cells, which make writes and you never open: the two leaf cells,
# the scaffold's blocks and the reference blocks.
MAGDIR  := results/mag
# The plugin's macro, which registers the sky130_magic PCell library in batch mode.
KMP_LYM := $(KMP_PY)/../pymacros/klayout_magic_pcells.lym

.PHONY: all check layout gen cells scaffold ref refcheck clean FORCE

all: check

results:
	@mkdir -p results

# One Magic run per block, each with its own report, joined for check.py: both
# files hold a my_inv, and one Magic can't read two cells of the same name.
results/report-my_buf.txt:  export AD104_CELL := my_buf
results/report-my_and2.txt: export AD104_CELL := my_and2
results/report-my_buf.txt results/report-my_and2.txt: results/report-%.txt: gds/%.gds tcl/verify_gds.tcl | results
	@echo "== magic: DRC and extract   (gds/$*.gds)"
	$(call ad104_magic,tcl/verify_gds.tcl,$@,results/magic_$*.log)

results/report.txt: results/report-my_buf.txt results/report-my_and2.txt
	@cat $^ > $@

results/lvs.done: results/report.txt spice/cells_sch.spice
	@echo "== netgen: are they the circuits you meant?"
	@for c in my_buf my_and2; do \
	  $(NETGEN) -batch lvs "results/$$c.lvs.spice $$c" \
	    "spice/cells_sch.spice $$c" "$(SETUP)" results/$$c.lvs.report \
	    > results/netgen_$$c.log 2>&1 || true; \
	done
	@touch $@

# The simulation is skipped, without failing the build, when the block is not
# finished yet - check.py then reports the layout problems instead of ngspice
# reporting a missing port.
results/and2.log: results/lvs.done src/mktb.py
	@echo "== ngspice: the four rows of the truth table"
	@$(PYTHON) src/mktb.py > results/mktb.log 2>&1 || \
	  echo "   (skipped: $$(tail -1 results/mktb.log))"
	@if [ -f results/and2_tb.spice ]; then \
	  cat results/mktb.log; \
	  cd results && $(NGSPICE) -b and2_tb.spice </dev/null > and2.log 2>&1 || true; \
	else touch $@; fi

layout: results/lvs.done
	@$(PYTHON) src/check.py --layout-only

check: results/and2.log
	@$(PYTHON) src/check.py

# The generated inverter. Every step reruns every time.
gen: | results
	@test -f gds/my_inv_gen.gds || { echo "gds/my_inv_gen.gds does not exist yet. You make it in Part 7 of the lab."; exit 1; }
	@rm -f results/my_inv_gen.lvs.report
	@echo "== magic: DRC and extract   (gds/my_inv_gen.gds)"
	$(call ad104_magic,tcl/verify_gen_gds.tcl,results/gen_report.txt,results/magic_gen.log)
	@echo "== netgen: is it the inverter?"
	@$(NETGEN) -batch lvs "results/my_inv_gen.lvs.spice my_inv_gen" \
	   "spice/my_inv_gen_sch.spice my_inv_gen" "$(SETUP)" results/my_inv_gen.lvs.report \
	   > results/netgen_gen.log 2>&1 || true
	@echo "== klayout-magic-pcells: the layers Magic generates"
	$(call ad104_layers,gds/my_inv_gen.gds,my_inv_gen)
	@$(PYTHON) src/check_gen.py

cells: | results
	@mkdir -p $(MAGDIR)
	@rm -f $(MAGDIR)/my_inv.mag $(MAGDIR)/my_nand2.mag
	@AD104_MAG=$(MAGDIR) $(MAGICB) tcl/inv.tcl   > results/cells.log 2>&1 || true
	@AD104_MAG=$(MAGDIR) $(MAGICB) tcl/nand2.tcl >> results/cells.log 2>&1 || true
	@test -f $(MAGDIR)/my_nand2.mag || { echo "nand2.tcl failed - read results/cells.log"; exit 1; }
	@test -f $(MAGDIR)/my_inv.mag   || { echo "inv.tcl failed - read results/cells.log"; exit 1; }
	@echo "wrote $(MAGDIR)/my_inv.mag and $(MAGDIR)/my_nand2.mag"

scaffold: cells
	@mkdir -p gds
	@rm -f gds/my_buf.gds gds/my_and2.gds $(MAGDIR)/my_buf.mag $(MAGDIR)/my_and2.mag
	@AD104_MAG=$(MAGDIR) $(MAGICB) tcl/scaffold.tcl > results/scaffold.log 2>&1 || true
	@test -f $(MAGDIR)/my_buf.mag || { echo "scaffold.tcl failed - read results/scaffold.log"; exit 1; }
	@AD104_MAG=$(MAGDIR) AD104_TO_GDS="my_buf $(CURDIR)/gds/my_buf.gds my_and2 $(CURDIR)/gds/my_and2.gds" \
	  $(MAGICB) tcl/to_gds.tcl >> results/scaffold.log 2>&1 || true
	@test -f gds/my_and2.gds || { echo "to_gds.tcl failed - read results/scaffold.log"; exit 1; }
	@echo "gds/my_buf.gds and gds/my_and2.gds reset to two placed cells"

ref: cells
	@rm -f solutions/buf_ref.gds solutions/and_ref.gds $(MAGDIR)/buf_ref.mag $(MAGDIR)/and_ref.mag
	@AD104_MAG=$(MAGDIR) $(MAGICB) tcl/compose.tcl > results/ref.log 2>&1 || true
	@test -f $(MAGDIR)/and_ref.mag || { echo "compose.tcl failed - read results/ref.log"; exit 1; }
	@AD104_MAG=$(MAGDIR) AD104_TO_GDS="buf_ref $(CURDIR)/solutions/buf_ref.gds and_ref $(CURDIR)/solutions/and_ref.gds" \
	  $(MAGICB) tcl/to_gds.tcl >> results/ref.log 2>&1 || true
	@test -f solutions/and_ref.gds || { echo "to_gds.tcl failed - read results/ref.log"; exit 1; }
	@echo "wrote solutions/buf_ref.gds and solutions/and_ref.gds"
	@rm -f solutions/inv_gen_ref.gds
	@$(KLAYOUT) -b -rm $(KMP_LYM) -r src/build_inv_gen_ref.py \
	  -rd out=solutions/inv_gen_ref.gds > results/ref_gen.log 2>&1 || true
	@test -f solutions/inv_gen_ref.gds || { echo "build_inv_gen_ref.py failed - read results/ref_gen.log"; exit 1; }
	@echo "wrote solutions/inv_gen_ref.gds"

# The references, checked the way your files are. These rerun every time.
results/report-buf_ref.txt: export AD104_CELL := buf_ref
results/report-and_ref.txt: export AD104_CELL := and_ref
results/report-buf_ref.txt results/report-and_ref.txt: results/report-%.txt: solutions/%.gds tcl/verify_gds.tcl FORCE | results
	$(call ad104_magic,tcl/verify_gds.tcl,$@,results/magic_$*.log)
results/report-buf_ref.txt results/report-and_ref.txt: export AD104_GDS = ../solutions/$(AD104_CELL).gds

refcheck: export AD104_CELL := inv_gen_ref
refcheck: export AD104_GDS := ../solutions/inv_gen_ref.gds
refcheck: results/report-buf_ref.txt results/report-and_ref.txt
	@echo "== the reference blocks, not yours"
	@cat results/report-buf_ref.txt results/report-and_ref.txt > results/report.txt
	@$(NETGEN) -batch lvs "results/buf_ref.lvs.spice buf_ref" \
	   "spice/cells_sch.spice my_buf" "$(SETUP)" results/buf_ref.lvs.report \
	   > results/netgen_buf_ref.log 2>&1 || true
	@$(NETGEN) -batch lvs "results/and_ref.lvs.spice and_ref" \
	   "spice/cells_sch.spice my_and2" "$(SETUP)" results/and_ref.lvs.report \
	   > results/netgen_and_ref.log 2>&1 || true
	@$(PYTHON) src/check.py --layout-only --suffix _ref
	@rm -f results/report.txt
	@echo "== the reference generated inverter, not yours"
	@rm -f results/inv_gen_ref.lvs.report
	$(call ad104_magic,tcl/verify_gen_gds.tcl,results/gen_report.txt,results/magic_gen_ref.log)
	@$(NETGEN) -batch lvs "results/inv_gen_ref.lvs.spice inv_gen_ref" \
	   "spice/my_inv_gen_sch.spice my_inv_gen" "$(SETUP)" results/inv_gen_ref.lvs.report \
	   > results/netgen_gen_ref.log 2>&1 || true
	$(call ad104_layers,solutions/inv_gen_ref.gds,inv_gen_ref)
	@$(PYTHON) src/check_gen.py --cell inv_gen_ref

FORCE:

clean:
	@rm -rf results && mkdir -p results && touch results/.gitkeep
	@echo "cleaned"
