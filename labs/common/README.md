# Shared pieces of the AD104-K checks

This folder is not a lab. Every lab's `make` grades the GDS file the student
saved from KLayout with the same programs AD104-M uses: Magic reads the file
and runs DRC and extraction, and netgen compares the netlist with the
schematic. Lab 03 and Lab 04's `make gen` also run the klayout-magic-pcells
plugin's generated-layers check, which reports implants, `npc` and `hvtp` that
Magic's DRC can't see. The pieces those checks share are here, so each lab uses
the same ones.

| File | What it is |
|---|---|
| `kcheck.mk` | Included by each lab's `Makefile`. Pins `PDK=sky130A`, names the tools and PDK files, exports `AD104_COMMON` (this folder) and `KMP_PY` (the plugin's Python package), and has two canned recipes: `ad104_magic` and `ad104_layers`. |
| `tcl/read_gds.tcl` | `ad104::read_gds GDS CELL`: Magic reads the student's file and loads the cell, or stops with a reason the student can act on. |
| `src/kcheck.py` | For each lab's `src/check.py`: `gds_error()` and `layers()`, which turns the layers check's JSON into summary lines and FAIL texts. |
| `test/` | A test of all three on the K reference inverter and on the same inverter without its `nsdm`. |

## Using them in a lab

The lab's `Makefile` includes `kcheck.mk` and calls the canned recipes. This is
the shape of Lab 03's check:

```make
include ../common/kcheck.mk

results/report.txt: gds/my_inv.gds tcl/verify_gds.tcl | results
	@echo "== magic: DRC and extract   (gds/my_inv.gds)"
	$(call ad104_magic,tcl/verify_gds.tcl,$@)

results/lvs.report: results/report.txt spice/my_inv_sch.spice
	@echo "== netgen: your layout vs the schematic"
	@$(NETGEN) -batch lvs "results/my_inv.lvs.spice my_inv" \
	   "spice/my_inv_sch.spice my_inv" "$(SETUP)" $@ > results/netgen.log 2>&1 || true

check: results/lvs.report
	$(call ad104_layers,gds/my_inv.gds,my_inv)
	@$(PYTHON) src/check.py
```

`$(call ad104_magic,SCRIPT,REPORT[,LOG])` deletes `REPORT` and the `.ext` files
in `results/`, runs `magic -dnull -noconsole -rcfile` with the PDK's
`sky130A.magicrc` (the command the plugin 0.6.1 re-spike ran the checker with)
on `SCRIPT` from the lab folder, and logs to `LOG` (default
`results/magic.log`). If `SCRIPT` wrote no `REPORT`, make stops and prints the
reason the GDS reader gave, or points at the log. Because the recipe deletes
`REPORT`, a lab that runs Magic once per GDS file, as Lab 04 must (`my_buf.gds`
and `my_and2.gds` each hold a `my_inv`), gives each run a report of its own and
joins them for its checker.

`$(call ad104_layers,GDS,CELL)` runs the plugin's command line on the saved file,
`PYTHONPATH=$(KMP_PY) python3 -m klayout_magic_pcells layers GDS --cell CELL --pdk sky130A --json results/CELL.layers.json`,
which is the check KLayout runs from `Magic > Check generated layers`. Its exit
status only says whether it found something, so make goes on, and the lab's
checker decides PASS or FAIL from the JSON.

The lab's `tcl/verify_gds.tcl` is its AD104-M `tcl/verify.tcl` with
`addpath ../mag` and `load my_inv` replaced by the reader, and the report lines
unchanged, so `check.py` reads them as before:

```tcl
source $env(AD104_COMMON)/tcl/read_gds.tcl
set out results
cd $out
ad104::read_gds ../gds/my_inv.gds my_inv
```

`ad104::read_gds` reads the file with a plain `gds read`, after setting
`gds flatglob *__kmp_*` and `gds flatglob sky130_fd_pr__*` so that the plugin's
PCell devices are flattened into the cell that places them. The first pattern
is for a file written by a script in KLayout's batch mode, which names each
device cell `<device>__kmp_<hash>`; the second is for a file saved from
KLayout's GUI, which names it after the device alone (`sky130_fd_pr__nfet_01v8`).
Before it reads, it deletes the cell's `.lvs.spice`, `.pex.spice` and `.ext`
from an earlier run. It stops Magic, writing the reason to
`results/gds_error.txt`, when the file is missing, when it has no cell of that
name (the message lists the file's top cells), or when Magic reads nothing in the
cell.

Each lab's `src/check.py` imports `kcheck.py`:

```python
import os
sys.path.insert(0, str(pathlib.Path(os.environ.get("AD104_COMMON", ROOT.parent / "common")) / "src"))
import kcheck

lines, layer_problems = kcheck.layers(RESULTS, "my_inv")
print("\n".join(lines))        # "      layers check           F1 0, F2 1, F3 2, F4 0"
problems += layer_problems
```

`kcheck.layers()` fails on every F1, F2, F3 and F4 finding, quoting the
plugin's text after the category name KLayout's browser shows. F1, F2 and F4
come before F3, because a missing implant also drops the contacts on that
diffusion, and the plugin's F3 text says so. Items the plugin marks as
information (F5, the device list) don't fail. A finding that Magic reads
nothing in the cell fails too, and is listed first. When the plugin is missing, the FAIL text tells the student
to update the workspace and load `.designinit` again; when the command ran but
wrote no JSON, it quotes the last line of `results/CELL.layers.log`.
`kcheck.gds_error(RESULTS)` returns the reader's reason, for a checker that
finds no report.

Run on its own, `python3 kcheck.py layers RESULTS CELL` prints what a checker
would.

## The test

```bash
make -C labs/common/test
```

It needs the plugin: the workspace's copy, or `KMP_PY` set to another one, as
the rig's `env.sh` does. Each case runs `make check` in `test/`, which stands in
for a lab: AD104-M Lab 03's check through `tcl/read_gds.tcl`, netgen against Lab
03's `spice/my_inv_sch.spice`, the layers check, and `check_inv.py`.

| Case | Layout | Expected |
|---|---|---|
| `reference` | `v_base.gds` | PASS: DRC 0 and 0, `Circuits match uniquely.`, layers check F1 0, F2 0, F3 0, F4 0 |
| `no-nsdm` | `v_no_nsdm.gds` | FAIL, with the F2 text that ends "To fix it, draw nsdm (93/44) over the n-diffusion, 0.125 um past it." |
| `reference-again` | `v_base.gds`, with the `no-nsdm` results still in `results/` | PASS |
| `no-file` | none | make stops: "There is no file gds/my_inv.gds." |
| `wrong-cell` | `v_base.gds`, checked as `inv_other` | make stops: "gds/my_inv.gds has no cell named inv_other. Its top cells are: my_inv." |
| `nothing-read` | a `my_inv` with nothing but `npc` | make stops: "Magic reads nothing in my_inv from gds/my_inv.gds" |
| `no-plugin` | `v_base.gds`, with `KMP_PY` pointing nowhere | FAIL: the layers check needs the plugin |
| `narrow-nfet` | `v_base.gds` with the nfet's diffusion 0.10 µm shorter, made by `test.sh` | FAIL: netgen's property error, `W = 0.55 um, and 0.65 um in the schematic (XM1)` |
| `long-nfet` | `v_base.gds` with the nfet's gate 0.03 µm wider, made by `test.sh` | FAIL: netgen's property error, `L = 0.18 um, and 0.15 um in the schematic (XM1)` |

It ends with `kcheck test: 9 of 9 passed`. `bash test/test.sh REF.gds NO_NSDM.gds`
runs the cases on two other files (the two resized inverters are always made
from `v_base.gds`), and each case's output is in
`test/results/test-<case>.txt`.

`v_base.gds` is the K reference inverter: the hand-drawn inverter with pin boxes
from the AD104-K spike (`inv_hand_pins.gds`), which the plugin 0.6.1 re-spike
called `v_base.gds`. `v_no_nsdm.gds` is Phase 0-K's variant of it with no `nsdm`.
Both have the top cell `my_inv`.

On the workbench image with plugin v0.6.3, the `no-nsdm` case printed:

```
      DRC, default rule set  9
      DRC, full rule set     2
      LVS                    Netlists do not match.
      layers check           F1 0, F2 1, F3 2, F4 0
```

and its layers check gave one F2, the gate that Magic reads as
`sky130_fd_pr__pfet_01v8` because no `nsdm` is over its diffusion, and two F3,
the two contact cuts on that diffusion, which Magic drops because the diffusion
has neither `nsdm` nor `psdm`. The seven cases took 4.9 s.

Both resized inverters are DRC clean and wired as the schematic, so netgen
ends its report with `Circuits match uniquely.` and then `Property errors were
found.`. `check_inv.py` fails them on that second line; a checker that reads
only the first passes both.
