# Lab 05 — What it costs

Writeup: [uoftasic.com/ad104-k → Lab 05](https://uoftasic.com/ad104-k/labs/lab-05-what-it-costs-overview.html)

This package extracts the Lab 03 inverter and the foundry's `inv_1` with every parasitic
capacitance kept, simulates both, and prints a table comparing their area, junction area,
capacitance and delay. In the writeup you measure both cells in KLayout and extract them with its
Magic menu first; `make` then runs the same extraction and the simulations.

## Run it

```bash
cd labs/lab-05-what-it-costs
klayout -e -n sky130A gds/my_inv.gds gds/sky130_fd_sc_hd__inv_1.gds &   # measure and extract
make
```

A clean run took 36 s when we timed it, and nearly all of that time goes into the three ngspice
runs: the fan-out deck, the two 31-stage ring oscillators, and the deck that measures the
capacitance on each cell's input and output.

By default it compares the reference Lab 03 inverter, in `gds/my_inv.gds`, with the foundry's.
To compare your own cell instead, copy it in with `make mine` and then run `make`:

```bash
make mine GDS=../lab-03-draw-an-inverter/gds/my_inv.gds
make
```

All three decks are wired around the port order in your extracted netlist rather than assuming one.
`git checkout gds/my_inv.gds` puts the reference cell back.

`make` reads `gds/my_inv.gds` with Magic through the shared GDS reader in
[`../common`](../common/README.md). The foundry's column comes from the PDK's own
`sky130_fd_sc_hd__inv_1.mag`.

## Targets

| Command | What it does |
|---|---|
| `make` | extract both cells with parasitics, simulate both, print the table |
| `make mine GDS=...` | copy your own Lab 03 cell in and compare that |
| `make table` | re-print from results already on disk, instantly |
| `make clean` | delete `results/` |

## Files

| Path | What it is |
|---|---|
| `gds/my_inv.gds` | the cell being compared, the Lab 03 reference inverter. `make mine` replaces it. |
| `gds/sky130_fd_sc_hd__inv_1.gds` | the foundry's inverter as GDS, for KLayout. `tcl/inv1_gds.tcl` wrote it from the PDK. |
| `tcl/pex.tcl` | extracts both cells with `ext2spice cthresh 0` |
| `spice/fo4.spice` | both cells driving four copies of themselves, in one deck |
| `src/mkfo4.py` | copies that deck into `results/`, wired for your cell's port order |
| `src/mkring.py` | writes two 31-stage ring oscillators |
| `src/mkcap.py` | writes a deck that measures the capacitance on each cell's input and output, transistors included |
| `src/ports.py` | reads your cell's port order out of its extracted netlist, for all three decks |
| `src/check.py` | reads everything and prints the comparison |
