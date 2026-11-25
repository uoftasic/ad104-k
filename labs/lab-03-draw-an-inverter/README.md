# Lab 03: Draw an inverter

Writeup: [uoftasic.com/ad104-k → Lab 03](https://uoftasic.com/ad104-k/labs/lab-03-draw-an-inverter-overview.html)

You draw a CMOS inverter in KLayout, box by box and layer by layer, starting from a frame that
already has the n-well, rails and taps, and keep going until the cell is DRC clean under both rule
sets, every implant covers what Magic would draw, and netgen matches it to the schematic.

## Run it

```bash
cd labs/lab-03-draw-an-inverter
make scaffold                        # lay down the frame (also: start over)
klayout -e -n sky130A gds/my_inv.gds &   # open it in KLayout, and draw there
make                                 # check what you have, about two seconds
```

You draw in KLayout and check with its Magic menu (Magic's DRC, the generated-layers check, the
ports check, netgen's LVS and Magic's extraction); the writeup takes you through it. `make` runs
the same Magic, netgen and layers check on the saved file and tells you in words what it found and
what to fix next. Save in KLayout (`File → Save`) before every `make`, because the checker reads
`gds/my_inv.gds` from disk and never sees edits you haven't saved.

`make` needs the klayout-magic-pcells plugin from the workspace
(`/foss/designs/klayout/salt/klayout-magic-pcells`), or `KMP_PY` pointing at the plugin's
`python` folder; without it the layers check fails and says how to get it.

## Targets

| Command | What it does |
|---|---|
| `make` | DRC both ways, extract, LVS, the layers check, verdict |
| `make scaffold` | **throw your cell away**, back to the empty frame |
| `make ref` | rebuild `solutions/inv_ref.gds` from `src/build_inv_ref.py` |
| `make refcheck` | run every check against the reference instead of yours |
| `make clean` | delete `results/` |

## Files

| Path | What it is |
|---|---|
| `gds/my_inv.gds` | **your cell** |
| `tcl/frame.tcl` | the frame: n-well, rails, taps, drawn by Magic and written as GDS. What `make scaffold` runs. |
| `tcl/verify_gds.tcl` | Magic reads `gds/my_inv.gds` (or the reference), runs DRC both ways, and extracts it, once for LVS and once with every parasitic capacitance for Lab 05 |
| `src/check.py` | reads the Magic, netgen and layers-check reports and prints the verdict |
| `src/build_inv_ref.py` | the reference cell, drawn shape by shape with the rule behind every number. Read it after yours passes. |
| `spice/my_inv_sch.spice` | the schematic side of LVS |
| `solutions/inv_ref.gds` | the finished reference. Open it after yours works. |

The GDS reader, the layers step and the shared parts of the checker are in
[`labs/common/`](../common/README.md).
