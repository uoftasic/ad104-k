# Capstone: Place and route

Writeup: [uoftasic.com/ad104-k → Capstone](https://uoftasic.com/ad104-k/labs/capstone-place-and-route-overview.html).
The writeup has the steps, the expected output and the explanations; this file is a quick
reference.

You place four standard cells in a row, route the three wires between them by hand, and then run
a timing simulation of the extracted layout. The four cells make this circuit:

```
   Q  = DFF(CLK, D)          sky130_fd_sc_hd__dfxtp_1
   n1 = Q  AND A             sky130_fd_sc_hd__and2_0
   n2 = n1 AND B             sky130_fd_sc_hd__and2_0
   Y  = BUF(n2)              sky130_fd_sc_hd__buf_1
```

## Run it

```bash
cd labs/capstone-place-and-route
make scaffold                            # four cells placed, nothing wired
klayout -e -n sky130A gds/datapath.gds &  # route and check the block in KLayout
```

You do the work in KLayout: routing, texts and pin boxes, the tap cells, and the checks in its
Magic menu (DRC, extraction, LVS with netgen, Check ports). Save the block with `File → Save`
before each check, because the checker reads `gds/datapath.gds` from disk. Then, from the same
folder:

```bash
make layout       # DRC + LVS only, about 1.2 s
make              # ...and the timing, about 13 s
```

`make` reads your GDS with Magic and netgen, the same programs the Magic menu runs.

`spice/datapath_sch.spice` includes the cell library's own SPICE by absolute path
(`/foss/pdks/...`), because that is where `$PDK_ROOT` points in the workbench image. If your
`PDK_ROOT` is somewhere else, edit that one line.

## Targets

| Command | What it does |
|---|---|
| `make` | DRC both ways, LVS, then the timing |
| `make layout` | just DRC and LVS, about 1.2 s; the loop to use while routing |
| `make scaffold` | **throw your routing away**, back to four placed cells |
| `make ref` / `make refcheck` | build and check the reference block |
| `make clean` | delete `results/` |

## Files

| Path | What it is |
|---|---|
| `gds/datapath.gds` | **your block** |
| `gds/sky130_fd_sc_hd__tapvpwrvgnd_1.gds` | the tap cell on its own, which you import in Part 5 |
| `tcl/place.tcl` | the placement, four `getcell` calls; Magic writes both GDS files |
| `tcl/route_ref.tcl` | the reference: every wire and every via, with the reason for each coordinate |
| `tcl/verify_gds.tcl` | reads your GDS, then DRC both ways, extract, PEX-extract |
| `spice/datapath_sch.spice` | the netlist you were given, for LVS |
| `src/check.py` | prints the summary, then PASS or FAIL with the reason |
| `src/mktiming.py` | builds the testbench around your port order, and reads the setup time out of the Liberty file |
| `solutions/datapath_ref.gds` | the reference block, which `make ref` writes |
| `solutions/README.md` | the decisions in the reference, and what to break to see why |

The check also uses `../common/` (the GDS reader `tcl/read_gds.tcl` and `src/kcheck.py`), which
every AD104-K lab shares.
