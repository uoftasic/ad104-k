# Lab 01 - what KLayout loads when this terminal starts it.
#
# make runs it as   klayout -zz -r src/klayout_env.py
# and src/check.py reads the output (results/klayout_env.txt). It prints one
# line per technology and one per library KLayout registered at start-up:
#
#   TECH sky130A
#   LIB sky130_magic
#
# The sky130A technology comes from the PDK's KLayout folder and the
# sky130_magic library from the klayout-magic-pcells plugin; both are on
# KLAYOUT_PATH only after the workspace's .designinit has run.
import pya

for name in pya.Technology.technology_names():
    print(f"TECH {name}")
for name in pya.Library.library_names():
    print(f"LIB {name}")
