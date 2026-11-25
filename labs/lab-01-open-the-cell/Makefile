# AD104-K Lab 01 - open a cell you did not draw
#
#   make          inspect the foundry inverter, check KLayout, print a verdict  (~6 s)
#   make clean    delete results/
#
# The lab has you open the cell in KLayout and check it yourself with the
# Magic menu. This Makefile checks the same things in batch: Magic on the
# PDK's own copy of the cell, netgen against the foundry's netlist, and
# KLayout started the way your terminal starts it.

include ../common/kcheck.mk

KLAYOUT ?= klayout

CELL     := sky130_fd_sc_hd__inv_1
PDKSPICE := $(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice

.PHONY: all check klayout-env clean

all: check

results:
	@mkdir -p results

results/report.txt: tcl/inspect.tcl | results
	@echo "== magic: load, DRC, extract   ($(CELL))"
	$(call ad104_magic,tcl/inspect.tcl,$@)

results/lvs.report: results/report.txt
	@echo "== netgen: layout vs the foundry's own netlist"
	@$(NETGEN) -batch lvs \
	  "results/$(CELL).lvs.spice $(CELL)" \
	  "$(PDKSPICE) $(CELL)" \
	  "$(SETUP)" $@ > results/netgen.log 2>&1 || true
	@test -f $@ || { echo "   netgen wrote no report. Read results/netgen.log"; exit 1; }

# Runs on every make, because what it checks is this terminal's environment.
klayout-env: | results
	@echo "== klayout: the technology and libraries it loads"
	@$(KLAYOUT) -zz -r src/klayout_env.py > results/klayout_env.txt 2>&1 || true

check: results/lvs.report klayout-env
	@$(PYTHON) src/check.py

clean:
	@rm -rf results && mkdir -p results && touch results/.gitkeep
	@echo "cleaned"
