# Lab 04 — A buffer and an AND gate

Writeup: [uoftasic.com/ad104-k → Lab 04](https://uoftasic.com/ad104-k/labs/lab-04-buffer-and-and-overview.html)

Two blocks built from cells you already have: a buffer from two inverters, and an AND gate from a
NAND and an inverter. You wire the cells together and give the blocks their ports in KLayout,
without drawing any new transistors. A third cell, `my_inv_gen`, is the same inverter with its two
transistors placed as PCells from the klayout-magic-pcells plugin, which draws them with Magic's
device generator.

## Run it

```bash
cd labs/lab-04-buffer-and-and
make scaffold     # two blocks, each with its two cells already placed
klayout -e -n sky130A gds/my_and2.gds &
```

You open, wire, label and save the blocks in KLayout, as the writeup describes. Then, from
`labs/lab-04-buffer-and-and`:

```bash
make layout       # DRC and LVS of both blocks
make              # the same, then the AND gate's truth table
make gen          # DRC, LVS and the layers check of gds/my_inv_gen.gds
```

The full `make` took 10.3 s on a timed run, and nearly all of that is ngspice reading the
SKY130 model library for the truth-table simulation. `make layout` took 1.7 s, so use it while
you are wiring.

`make` grades your GDS files with Magic and netgen, through the shared pieces in
[`../common`](../common/README.md). `make gen` also runs the plugin's generated-layers check,
which needs the workspace's copy of the plugin; `.designinit` sets it up.

## Targets

| Command | What it does |
|---|---|
| `make` | DRC + LVS both blocks, then simulate the AND |
| `make layout` | just the DRC and LVS part |
| `make gen` | DRC + LVS + layers check of the generated inverter, `gds/my_inv_gen.gds` |
| `make scaffold` | **throw your work away**, back to two placed cells in each block |
| `make cells` | rebuild the two leaf cells in `results/mag/` (`make scaffold` runs it first) |
| `make ref` / `make refcheck` | build and check the reference blocks and the reference generated inverter |
| `make clean` | delete `results/` |

## Files

| Path | What it is |
|---|---|
| `gds/my_buf.gds`, `gds/my_and2.gds` | **your blocks**, each with the cells it places: `my_inv` (the Lab 03 reference inverter) and `my_nand2` |
| `gds/my_inv_gen.gds` | **your generated inverter**, once you have saved it |
| `tcl/inv.tcl` | the Lab 03 inverter, so this lab stands alone |
| `tcl/nand2.tcl` | how the NAND was drawn, commented. Read it. |
| `tcl/scaffold.tcl` | the two blocks with their cells placed and nothing wired |
| `tcl/to_gds.tcl` | writes Magic's blocks as the GDS files you open |
| `tcl/compose.tcl` | the reference blocks |
| `src/build_inv_gen_ref.py` | the reference generated inverter, built in KLayout from the plugin's PCells |
| `tcl/verify_gds.tcl` | DRC both ways, extract, PEX-extract, one block per run |
| `tcl/verify_gen_gds.tcl` | DRC both ways and extract, for `make gen` |
| `spice/cells_sch.spice` | the schematic side of LVS, all four cells |
| `spice/swapped_sch.spice` | the NAND with A and B exchanged |
| `spice/my_inv_gen_sch.spice` | the inverter under the name `my_inv_gen` |
| `src/mktb.py` | builds the testbench around **your** netlist's port order |
| `src/check.py` | reads the results of `make` and prints PASS or FAIL with the reason |
| `src/check_gen.py` | reads the results of `make gen` and prints PASS or FAIL with the reason |
| `solutions/README.md` | three decisions in the reference worth arguing about |
