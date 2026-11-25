# Lab 02: Break it on purpose

Writeup: [uoftasic.com/ad104-k → Lab 02](https://uoftasic.com/ad104-k/labs/lab-02-break-it-on-purpose-overview.html)

This package holds five copies of the same inverter. Each one has a single mistake in it that
breaks a real SKY130 rule, and your job is to fix all five.

## Run it

```bash
cd labs/lab-02-break-it-on-purpose
make
```

A run takes about 4 seconds (3.8 s on a timed clean run). On the cells as shipped it ends in
`FAIL` and lists all five as still to fix.

To fix a cell, open it in KLayout from this folder:

```bash
klayout -e -n sky130A gds/drc_02.gds &
```

In KLayout, choose `Magic → Run Magic DRC...` (Style `drc(full)`, Mode Flat) and read the rule
in the Marker Database Browser. Look it up in the
[DRC error decoder](https://uoftasic.com/ad104-k/reference/drc-error-decoder.html), change the
shapes, save with `File → Save`, and run `make` again.

## Targets

| Command | What it does |
|---|---|
| `make` | DRC both ways + LVS on all five, verdict |
| `make reset` | **throw your fixes away** and rebuild the broken cells |
| `make solutions` | write the answer key into `solutions/` |
| `make clean` | delete `results/` |

## Files

| Path | What it is |
|---|---|
| `gds/drc_0*.gds` | the five broken cells; these are what you edit |
| `tcl/make_broken.tcl` | how they were broken, with one `BREAK` comment per cell, so this is the answer key |
| `tcl/make_fixed.tcl` | the same generator with the five numbers put back |
| `tcl/to_gds.tcl` | writes Magic's cells as the GDS files, for `make reset` and `make solutions` |
| `tcl/verify_gds.tcl` | what `make` runs in Magic: DRC both ways and extract, for all five |
| `spice/inv_sch.spice` | what an inverter is supposed to be, for LVS |
| `solutions/` | the five fixed cells, and how to get unstuck without reading them |

`make` reads the GDS files with Magic and compares them with `spice/inv_sch.spice` in netgen,
the same programs the Magic menu runs in KLayout.
