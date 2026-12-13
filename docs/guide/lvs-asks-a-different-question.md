# Layout versus schematic (LVS)

DRC asks whether a layout *can be manufactured*. LVS asks a different question: whether the
layout *is the circuit you meant*.

The two questions are independent. A layout can be perfectly manufacturable and
still be a short circuit, and a layout can be exactly the right circuit and still be impossible
to build. You need both answers, and they come from different tools.

## netgen

The LVS tool you'll use is **netgen**, which compares two SPICE netlists as graphs. It
ignores coordinates, port order, and the names of devices and internal nets. Instead it walks
through the two circuits and asks whether there is a one-to-one correspondence between their
devices and between their nets. The names of the cell's pins are the exception, and the first
failure below is what you get when they disagree.

In KLayout you run it from the menu: `Magic → LVS with netgen...`. Its dialog has two fields:

| Field | What goes in it |
|---|---|
| `Schematic` | the schematic netlist, a `.spice` file in the lab's `spice/` folder. Type its path, relative to the folder you started KLayout in, or click `Browse...` and pick it |
| `Subcircuit` | the subcircuit in that file to compare with. The list fills from the file, and picks the one named like your cell if there is one |

With `OK`, Magic extracts your layout, netgen compares the netlist with the schematic, and the
message gives the verdict in its first line: `inv_ref matches my_inv in my_inv_sch.spice.`, or
`inv_ref does not match my_inv in my_inv_sch.spice.` followed by what the report marks. Because
you pick the subcircuit, your top cell doesn't have to be named like it: here the cell `inv_ref`
matched the schematic's `my_inv`.

Behind the message are two windows. One is netgen's report, which opens at its end, where the
verdict is. The other is the Marker Database Browser, whose `netgen` category sorts what
differs: `result`, `nets that differ`, `net only in the layout`, `device mismatch` and `pins`.

The plugin runs netgen with the PDK's setup file,
`$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl`. The setup file is easy to treat as a
formality, but netgen depends on it. It tells netgen that `sky130_fd_pr__nfet_01v8` has
interchangeable source and drain, which W and L to compare and with what tolerance, and which
properties to ignore. Without it, netgen reports every symmetric device as a mismatch.

### netgen in a terminal

In [Lab 04, Part 6](../labs/lab-04-buffer-and-and-overview.md#part-6-meet-the-pin-swap-message)
you type netgen yourself in a terminal, from the lab folder, on the netlist that
`Extract with Magic...` wrote beside the layout:

```bash
netgen -batch lvs "gds/my_and2.magic.spice my_nand2" "spice/swapped_sch.spice my_nand2" \
  $PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl
```

The command takes three arguments: your layout netlist and the cell in it, the schematic netlist
and the cell in it, and the PDK's setup file. netgen prints the comparison and writes the same
report to `comp.out` in the folder you ran it from. When `make` runs netgen, it adds a fourth
argument, the file to write the report to (`results/lvs.report` in Lab 03), and reads the result
from there.

## A match

```
Final result: Circuits match uniquely.
```

The word "uniquely" means that netgen found exactly one correspondence between the two circuits. A symmetric circuit can have several, and when it does, netgen says so.

netgen prints the same final result when every device is wired as the schematic says but one has
a different W or L. The report then goes on with `Property errors were found.`, or, when the
device is inside a cell the block places, with that cell's name under `The following cells had
property errors:`. Further up, after `with property errors.`, it lists each device and the value
on each side:

```
Netlists match uniquely with property errors.
sky130_fd_pr__nfet_01v8:0 vs. sky130_fd_pr__nfet_01v8:M1:
 w circuit1: 0.55   circuit2: 0.65   (delta=16.7%, cutoff=1%)
```

Circuit 1 is your layout and circuit 2 the schematic, so this nfet is 0.55 µm wide where the
schematic's `XM1` is 0.65 µm. A report like this is not a match, and `make` fails it.

## Two failures to recognise

### "Netlists match uniquely" with "failed pin matching"

This is the more confusing of the two failures, so in
[Lab 04, Part 6](../labs/lab-04-buffer-and-and-overview.md#part-6-meet-the-pin-swap-message) you
produce it on purpose, by running netgen against `spice/swapped_sch.spice`, a schematic with the
NAND's two inputs exchanged:

```
Netlists match uniquely.

Subcircuit pins:
Circuit 1: my_nand2                        |Circuit 2: my_nand2
-------------------------------------------|-------------------------------------------
VPWR                                       |VPWR
Y                                          |Y
VGND                                       |VGND
B                                          |A **Mismatch**
A                                          |B **Mismatch**

Final result: Top level cell failed pin matching.
```

The report is making two separate statements, and it helps to read them apart:

- **The topology is right.** The layout has four devices, wired exactly as the schematic says.
- **Two names are on the wrong shapes.** To make the match work, netgen had to swap `A` and `B`.

A NAND is symmetric in its inputs, so the circuit still works, and nothing else in the flow will
ever notice the swap: simulation passes and DRC passes. The timing model is wrong all the same,
because in a series NMOS stack the input nearest the output is measurably faster than the one
nearest ground.

To fix it, swap the two texts in the layout, not in the schematic.

The same final line, `Top level cell failed pin matching`, is what you get when a text has no
pin box under it: the net has its name, but the cell has no port for netgen to match
([Drawing in KLayout](drawing-in-klayout.md#texts-and-pin-boxes)).

### Different device or net counts

When the counts differ, something is missing from one of the circuits, or is in it as the
wrong thing. In these labs the cause is almost always one of these:

- **A wire that doesn't land.** Your li (local interconnect) or metal wire stops 0.02 µm short of the pin it was
  meant to touch, so the layout has one more net than the schematic, and one input floats.
- **A missing text or pin box.** Without both there is no port, and so nothing for netgen to compare.
- **A missing tap**, which turns the bulk terminals into invented nodes.
  [The full DRC rule set](../guide/the-rule-set-you-are-not-running.md) explains this.
- **The wrong device flavour**, such as `pfet_01v8` in the layout where the schematic says
  `pfet_01v8_hvt`. Netgen reports this as a device class with no partner.

Here is that last case, Lab 03's reference inverter with its `hvtp` box deleted, in netgen's report
window:

![netgen's report on an inverter whose PMOS has no hvtp.](../assets/img/ad104k-g-netgen-report.png){fig-alt="netgen's report window scrolled to its end. Net VPWR, A and Y each list sky130_fd_pr__pfet_01v8 on the left, the layout, and sky130_fd_pr__pfet_01v8_hvt on the right, the schematic. Under DEVICE mismatches, the layout's instance sky130_fd_pr__pfet_01v8:1 faces the schematic's sky130_fd_pr__pfet_01v8_hvt:M2. Then Netlists do not match, the subcircuit pins VPWR, A, Y and VGND on both sides, and Final result: Netlists do not match."}

*The left column is your layout, the right one the schematic. Each net that touches the PMOS
names `pfet_01v8` on the left and `pfet_01v8_hvt` on the right.*

Whatever the cause, read the report from the bottom up. The last table before `Final result:`
names the device or net that couldn't be matched, and that name points you at the problem.

## Where the schematic netlist comes from

In this course the schematic netlist comes from a file. Each lab ships a small `.spice` file with
the circuit written out by hand, because a hand-written netlist is unambiguous and runs in a bare
container:

```spice
.subckt my_inv A Y VPWR VGND
XM1 Y A VGND VGND sky130_fd_pr__nfet_01v8     w=0.65 l=0.15
XM2 Y A VPWR VPWR sky130_fd_pr__pfet_01v8_hvt w=1    l=0.15
.ends
```

In a real project it comes from your schematic editor. With XSchem, which you used in AD103, the
command is `xschem -n -s -q -x file.sch`. There is one trap here that's worth knowing about now,
so that it doesn't cost you an afternoon later:

> If you netlist a schematic on its own, XSchem writes its devices at the top level with no
> `.subckt` around them, and netgen then says `Cannot find cell my_inv`. Instead, netlist a
> *wrapper* schematic that instantiates your symbol, so that the netlist has a subcircuit in it
> for netgen to compare.

## Why the labs run LVS {#why-every-lab-runs-lvs}

DRC failures are loud and local: the Marker Database Browser puts a marker on the spot and names
the rule, so they're cheap to fix. LVS failures are quiet, and the cause can be anywhere in the
cell.

Take a wire that stops 0.02 µm short of its pin. At any zoom you would normally use, it looks
perfect. It passes DRC, because a gap doesn't violate any rule, and it extracts without
complaint. Netgen is the only tool in the flow that notices, because it counts the nets and finds
one too many.

That's why every lab in this course except Lab 05 runs LVS, including Lab 02. In Lab 02 the
point is that **erasing the shape that broke a DRC rule doesn't fix it**: the DRC count drops to
zero, but LVS immediately reports that the cell is no longer an inverter.
