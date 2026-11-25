# Lab 01: Open a cell you did not draw

Writeup: [uoftasic.com/ad104-k → Lab 01](https://uoftasic.com/ad104-k/labs/lab-01-open-the-cell-overview.html)

In this lab you open the foundry's own inverter, `sky130_fd_sc_hd__inv_1`, in KLayout, measure
it, and check it with the Magic menu: DRC under both rule sets, extraction, and LVS against the
foundry's netlist. This package checks the same things and prints a verdict.

## Run it

Open the cell in KLayout from this folder:

```bash
cd labs/lab-01-open-the-cell
klayout -e -n sky130A gds/sky130_fd_sc_hd__inv_1.gds &
```

When you've done the lab's checks in KLayout, run the checker:

```bash
make
```

It ends in `PASS`. The full rule set reports three violations on the foundry's cell, which is
what it should report, and the writeup explains why. `make` also starts KLayout in the
background to check that it loads the `sky130A` technology and the plugin's `sky130_magic`
library, so it fails in a terminal where the workspace's `.designinit` hasn't run. A run took
10.6 s the first time in a new container and 4.9 s after that.

## Targets

| Command | What it does |
|---|---|
| `make` | load, DRC both ways, extract, LVS, KLayout's technology and libraries, verdict |
| `make clean` | delete `results/` |

## Files

| Path | What it is |
|---|---|
| `gds/sky130_fd_sc_hd__inv_1.gds` | the cell you open in KLayout, as Magic writes it from the PDK |
| `spice/inv_1_sch.spice` | the cell's subcircuit from the foundry's netlist, for LVS in KLayout |
| `tcl/inspect.tcl` | what `make` runs in Magic: DRC both ways and extraction, on the PDK's own copy of the cell |
| `tcl/inv1_gds.tcl` | how `gds/sky130_fd_sc_hd__inv_1.gds` was written |
| `src/klayout_env.py` | lists the technologies and libraries KLayout loads, for `make` |
| `src/check.py` | reads the results and prints the verdict |

There is nothing to edit in this lab. The cell is the foundry's, so what the lab checks is your
toolchain and not a layout of your own. `make` grades the PDK's copy of the cell, not the GDS
file in `gds/`. Extract with Magic writes `gds/sky130_fd_sc_hd__inv_1.magic.spice`, and the
repo's `.gitignore` keeps it out of `git status`.
