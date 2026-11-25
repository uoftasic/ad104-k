# What every AD104-K lab Makefile shares. A lab includes it near the top:
#
#     include ../common/kcheck.mk
#
# It pins the PDK (the image ships with PDK=ihp-sg13g2), names the tools and the
# PDK files the checks use, and gives two canned recipes, for the two programs
# that grade a GDS file: Magic, with the lab's own script, and the
# klayout-magic-pcells plugin's generated-layers check. README.md beside this
# file shows a lab's rules written with them.

export PDK      := sky130A
export PDK_ROOT ?= /foss/pdks

MAGIC   ?= magic
NETGEN  ?= netgen
PYTHON  ?= python3
MAGICRC := $(PDK_ROOT)/sky130A/libs.tech/magic/sky130A.magicrc
SETUP   := $(PDK_ROOT)/sky130A/libs.tech/netgen/sky130A_setup.tcl

# This folder. The labs' Magic scripts source tcl/read_gds.tcl from it, and
# their checkers import src/kcheck.py from it.
export AD104_COMMON := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

# The plugin's Python package. The workspace keeps the plugin in
# klayout/salt/klayout-magic-pcells; KMP_PY set in the environment wins.
DESIGNS ?= /foss/designs
export KMP_PY ?= $(DESIGNS)/klayout/salt/klayout-magic-pcells/python

# $(call ad104_magic,SCRIPT,REPORT[,LOG])
# Runs Magic on SCRIPT from the lab folder, with the log in LOG (default
# results/magic.log). It deletes REPORT and the .ext files in results/ first, so
# a run that fails can't leave an old report or an old extraction behind. When
# SCRIPT writes no REPORT, make stops with the reason the GDS reader gave, or
# points at the log. A lab that runs Magic once per GDS file gives each run a
# REPORT of its own.
define ad104_magic
@rm -f $(2) results/gds_error.txt results/*.ext
@$(MAGIC) -dnull -noconsole -rcfile $(MAGICRC) $(1) > $(or $(3),results/magic.log) 2>&1 || true
@test -f $(2) || { if [ -f results/gds_error.txt ]; then sed 's/^/   /' results/gds_error.txt; \
   else echo "   Magic wrote no report. Read $(or $(3),results/magic.log)"; fi; exit 1; }
endef

# $(call ad104_layers,GDS,CELL)
# The plugin's generated-layers check, the same check as Magic > Check generated
# layers in KLayout: it compares the implants, npc and hvtp drawn in CELL of GDS
# with what Magic writes for the same devices. It writes
# results/CELL.layers.json for the lab's checker (kcheck.layers() reads it) and
# results/CELL.layers.log. Its exit status says only whether it found
# something, so make goes on either way and the checker gives the verdict.
define ad104_layers
@rm -f results/$(2).layers.json
@PYTHONPATH="$(KMP_PY)" $(PYTHON) -m klayout_magic_pcells layers $(1) --cell $(2) --pdk sky130A \
   --json results/$(2).layers.json > results/$(2).layers.log 2>&1 || true
endef
