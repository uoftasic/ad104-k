# AD104-K Capstone - place and route it yourself
#
#   make           DRC both ways, LVS, then time the path            (~13 s)
#   make layout    just the DRC and LVS part                          (~1.2 s)
#   make scaffold  throw your routing away, back to four placed cells
#   make ref       build solutions/datapath_ref.gds
#   make refcheck  run every check against the reference block
#   make clean     delete results/
#
# You draw in KLayout and save gds/datapath.gds; make grades that file with
# Magic and netgen, the programs that KLayout's Magic menu runs.

include ../common/kcheck.mk

NGSPICE ?= ngspice

.PHONY: all check layout scaffold ref refcheck clean

all: check

results:
	@mkdir -p results

results/report.txt: gds/datapath.gds tcl/verify_gds.tcl | results
	@echo "== magic: DRC (both rule sets) and extract   (gds/datapath.gds)"
	$(call ad104_magic,tcl/verify_gds.tcl,$@)

results/lvs.report: results/report.txt spice/datapath_sch.spice
	@echo "== netgen: is it the netlist you were given?"
	@$(NETGEN) -batch lvs "results/datapath.lvs.spice datapath" \
	   "spice/datapath_sch.spice datapath" "$(SETUP)" $@ > results/netgen.log 2>&1 || true
	@test -f $@ || { echo "   netgen wrote no report. Read results/netgen.log"; exit 1; }

# The timing run is skipped, without failing the build, when the layout is not
# finished yet - check.py then reports the layout problems instead of ngspice
# reporting a missing port.
results/timing.log: results/lvs.report src/mktiming.py
	@echo "== ngspice: clock edge to output, on the extracted layout"
	@$(PYTHON) src/mktiming.py > results/mktiming.log 2>&1 || \
	  echo "   (skipped: $$(tail -1 results/mktiming.log))"
	@if [ -f results/timing.spice ]; then \
	  cat results/mktiming.log; \
	  cd results && $(NGSPICE) -b timing.spice </dev/null > timing.log 2>&1 || true; \
	else touch $@; fi

layout: results/lvs.report
	@$(PYTHON) src/check.py --layout-only

check: results/timing.log
	@$(PYTHON) src/check.py

scaffold: | results
	@mkdir -p gds && rm -f gds/datapath.gds
	@$(MAGIC) -dnull -noconsole -rcfile $(MAGICRC) tcl/place.tcl > results/place.log 2>&1 || true
	@test -f gds/datapath.gds || { echo "place.tcl failed - read results/place.log"; exit 1; }
	@echo "gds/datapath.gds reset to four placed cells, no wires"

ref: | results
	@rm -f solutions/datapath_ref.gds
	@$(MAGIC) -dnull -noconsole -rcfile $(MAGICRC) tcl/route_ref.tcl > results/ref.log 2>&1 || true
	@test -f solutions/datapath_ref.gds || { echo "route_ref.tcl failed - read results/ref.log"; exit 1; }
	@echo "wrote solutions/datapath_ref.gds"

# make refcheck reads the reference file with the same Magic script.
refcheck: export AD104_CELL := datapath_ref
refcheck: export AD104_GDS := ../solutions/datapath_ref.gds
refcheck: | results
	@echo "== the reference block, not yours"
	$(call ad104_magic,tcl/verify_gds.tcl,results/report.txt,results/magic_ref.log)
	@$(NETGEN) -batch lvs "results/datapath_ref.lvs.spice datapath_ref" \
	   "spice/datapath_sch.spice datapath" "$(SETUP)" results/lvs.report \
	   > results/netgen_ref.log 2>&1 || true
	@$(PYTHON) src/check.py --layout-only --cell datapath_ref; s=$$?; \
	  rm -f results/report.txt results/lvs.report; exit $$s

clean:
	@rm -rf results && mkdir -p results && touch results/.gitkeep
	@echo "cleaned"
