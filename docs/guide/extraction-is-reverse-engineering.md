# Extraction

A layout is a set of rectangles on mask layers. Extraction is a tool reading those rectangles
back and working out **what circuit they actually form**, which is not necessarily the circuit
you meant to draw. That's the reason to do it at all, because an extractor that reported your
intentions would tell you nothing you didn't already know.

## The menu entry

In this course Magic does the extraction, from KLayout's menu: `Magic → Extract with Magic...`.
Its dialog names the cell and asks for one choice, `Netlist only` or
`With parasitic capacitance`. With `OK`, the plugin exports the layout as it is in KLayout,
Magic reads it, works out the devices and the nets that join them, and writes a SPICE netlist.

You get three things back:

- a message, such as `Magic extracted inv_ref (netlist only).`, with the netlist's path;
- a window with the netlist as Magic wrote it, behind the Marker Database Browser (close the
  browser to see it);
- the netlist itself, `<cell>.magic.spice` in the folder of your GDS file, or
  `<cell>.magic.pex.spice` with parasitic capacitance. You can open it in a text editor later.

![The netlist window after Extract with Magic... on Lab 03's reference inverter.](../assets/img/ad104k-g-netlist.png){fig-alt="A window holding a short netlist: the comment line NGSPICE file created from inv_ref.ext - technology: sky130A, then .subckt inv_ref A Y VPWR VGND, an X0 line with sky130_fd_pr__nfet_01v8 and w=0.65 l=0.15, an X1 line with sky130_fd_pr__pfet_01v8_hvt and w=1 l=0.15, and .ends. A Close button at the bottom right."}

*The netlist window for `solutions/inv_ref.gds`, Lab 03's reference inverter.*

What Magic runs underneath is its `extract` and `ext2spice` commands, set up the way netgen
wants the netlist: no parasitic resistors, the subcircuits kept hierarchical, and no `.include`
of the device models. `make` runs the same commands on your saved file.

## Reading the netlist

Here is the netlist of Lab 03's reference inverter, from a copy whose top cell is called
`my_inv`, as yours is. Yours will have the same devices, though its ports may be listed
in a different order, depending on where you drew the texts, and its `ad`, `pd`, `as` and `ps`
will be your own, because they measure the diffusions you drew:

```spice
.subckt my_inv A Y VPWR VGND
X0 Y A VGND VGND sky130_fd_pr__nfet_01v8     ad=0.715 pd=3.5 as=0.6175 ps=3.2 w=0.65 l=0.15
X1 Y A VPWR VPWR sky130_fd_pr__pfet_01v8_hvt ad=1.1   pd=4.2 as=0.95   ps=3.9 w=1    l=0.15
.ends
```

Every field in it comes from something you drew:

| Field | Where it came from |
|---|---|
| `.subckt my_inv A Y VPWR VGND` | the four texts in the cell, each over a pin box, which makes it a port |
| `X0 Y A VGND VGND` | drain, gate, source and bulk, worked out from which shapes touch which |
| `w=0.65` | the **height** of the n-diffusion under the poly |
| `l=0.15` | the **width** of the poly stripe where it crosses |
| `ad=0.715` | the area of the drain diffusion, in µm² |
| `pd=3.5` | the perimeter of the drain diffusion, in µm |
| `sky130_fd_pr__pfet_01v8_hvt` | the device flavour, decided by which implant layer you drew |

`ad` and `pd` are easy to skim past, and they matter a great deal. Every square micron of drain
diffusion is a reverse-biased junction to the body (the p-substrate under the NMOS, the n-well
under the PMOS), and a reverse-biased junction is a capacitor, so the more drain area you draw,
the more capacitance sits on the drain. The
reference inverter's drain area is **4.2 times** the foundry's, and Lab 05 measures what that
costs.

## Node names you did not choose

Extracting a NAND gate gives you a node with a name like `a_300_260#`:

```spice
X0 a_300_260# A VGND VGND sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X3 Y B a_300_260# VGND     sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
```

That node is the diffusion shared between the two series NMOS transistors, the piece of silicon
between them with no contact on it. You never labelled it, so Magic named it after its
coordinates and added a `#` to mark it as internal. Seeing that name confirms that the two
devices share one strip of diffusion, which is what you drew them to do.

So a `#` in a node name is nothing to worry about in itself. It is a problem when a node *you*
labelled shows up with a `#`, because that means the text did not land on the shape you thought
it did.

## PMOS flavours {#pmos-flavours}

The two PMOS models below are not interchangeable:

```
sky130_fd_pr__pfet_01v8        # regular threshold
sky130_fd_pr__pfet_01v8_hvt    # high threshold
```

Which one you get depends on whether the `hvtp` implant layer (`hvtp.drawing - 78/44` in
KLayout's Layers panel) covers the gate. The foundry's standard cells all use the **hvt** PMOS.
If you draw a PMOS and forget the implant, you get the regular one instead, and:

- **DRC never mentions it**, because both are legal devices.
- `Check generated layers` doesn't either: a PMOS without `hvtp` is a correct regular PMOS.
- The layout looks identical to a correct one apart from a single missing rectangle.
- LVS fails with a device-class mismatch. That's the outcome you want, because it means the
  mistake has been caught.
- Without LVS you would ship a chip with the wrong threshold voltages everywhere.

Lab 03's checker looks for this mistake and names it when it finds it.

## Two kinds of extraction

The dialog's two choices give two different netlists of the same geometry:

| Choice | What you get |
|---|---|
| `Netlist only` | the devices only. This is what LVS wants |
| `With parasitic capacitance` | the devices, and every parasitic capacitance Magic found |

Magic normally throws away capacitances below a small threshold, and since most of them are
small, most of them go. With parasitic capacitance, it keeps every one. For the same reference
inverter:

```spice
.subckt my_inv A Y VPWR VGND
X0 Y A VGND VGND sky130_fd_pr__nfet_01v8     ...
X1 Y A VPWR VPWR sky130_fd_pr__pfet_01v8_hvt ...
C0 VPWR A 0.10808f
C1 VPWR Y 0.06727f
C2 A Y 0.02936f
C3 Y VGND 0.20685f
C4 A VGND 0.27253f
C5 VPWR VGND 1.33952f
.ends
```

That netlist has six capacitors that nobody drew. They're there because any two conductors near
each other form a capacitor, and a layout is full of conductors near each other.

**Use the plain netlist for LVS and the parasitic one for simulation**; Lab 05 and the capstone's
`make` simulate with the parasitic one. If you compare a parasitic netlist against a schematic
in netgen, the capacitors have nothing in the schematic to match, so the comparison produces
only noise.

## What extraction does not know

- **It does not know what you meant.** Checking the layout against what you meant is LVS's job,
  and that's the subject of the [next page](../guide/lvs-asks-a-different-question.md).
- **It does not model resistance.** Magic can extract resistors too, but that makes the flow
  much slower, and this course doesn't need it. Do keep in mind that li is about 12.8 Ω per
  square while metal1 is 0.125, so a long li wire is a real resistor, and the numbers in this
  course leave it out.
- **It does not model the third dimension beyond the layer stack**, which is why Magic is called
  a 2.5-D extractor. Its answers are good enough to be useful, but not good enough for sign-off.
