# AD104-K Lab 05 - what your drawing costs
#
#   make          extract both cells with parasitics and compare them  (~40 s)
#   make mine GDS=../lab-03-draw-an-inverter/gds/my_inv.gds
#                 copy YOUR Lab 03 cell in and compare that instead
#   make table    re-print the comparison from results already on disk
#   make clean    delete results/
#
# The cell called "yours" is gds/my_inv.gds, the Lab 03 reference inverter until
# you copy your own in. Magic reads it as KLayout saved it, with the shared
# GDS reader in ../common (README.md there); the foundry's inv_1 is the PDK's
# own .mag.

include ../common/kcheck.mk

NGSPICE ?= ngspice
GDS     ?=

.PHONY: all check table mine clean

all: check

results:
	@mkdir -p results

results/geom.txt: gds/my_inv.gds tcl/pex.tcl | results
	@echo "== magic: extract both cells, every capacitance kept"
	$(call ad104_magic,tcl/pex.tcl,$@)

results/fo4.log: results/geom.txt spice/fo4.spice src/mkfo4.py src/ports.py
	@echo "== ngspice: fan-out-of-4 delay, both cells, one deck"
	@$(PYTHON) src/mkfo4.py
	@cd results && $(NGSPICE) -b fo4.spice </dev/null > fo4.log 2>&1 || true

results/ring.log: results/geom.txt src/mkring.py src/ports.py
	@echo "== ngspice: two 31-stage ring oscillators"
	@$(PYTHON) src/mkring.py
	@cd results && $(NGSPICE) -b ring.spice </dev/null > ring.log 2>&1 || true

results/cap.log: results/geom.txt src/mkcap.py src/ports.py
	@echo "== ngspice: the capacitance on each cell's input and output"
	@$(PYTHON) src/mkcap.py
	@cd results && $(NGSPICE) -b cap.spice </dev/null > cap.log 2>&1 || true

check: results/fo4.log results/ring.log results/cap.log
	@$(PYTHON) src/check.py

table:
	@$(PYTHON) src/check.py

mine:
	@test -n "$(GDS)" || { echo "usage: make mine GDS=../lab-03-draw-an-inverter/gds/my_inv.gds"; exit 2; }
	@test -f "$(GDS)" || { echo "no such file: $(GDS)"; exit 2; }
	@cp "$(GDS)" gds/my_inv.gds
	@rm -rf results && mkdir -p results && touch results/.gitkeep
	@echo "copied $(GDS) into gds/my_inv.gds - now run make"

clean:
	@rm -rf results && mkdir -p results && touch results/.gitkeep
	@echo "cleaned"
