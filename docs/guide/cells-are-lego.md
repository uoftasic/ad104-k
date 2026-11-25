# Instances and hierarchy

By the end of Lab 03 you have drawn an inverter by hand, and you aren't going to draw a million
more of them that way.

From here on the work is **instancing**: you place copies of finished cells next to each other
and draw the wires between them. The rest of a chip is built the same way, and that's possible
because the hard part, the transistors, is drawn only once. You'll compose your first two blocks
this way in [Lab 04](../labs/lab-04-buffer-and-and-overview.md).

## Placing an instance

In KLayout you place an instance with the Instance tool. Press `I` (or click `Instance` in the
toolbar), and the Tool Options panel shows the `Instance` tab. `Library` says where the cell
comes from, `Local (no library)` for a cell already in your file, and `Cell` names it. Click in
the drawing, and the instance goes in with its origin at the click:

![The Instance tool placing a tap cell in the capstone.](../assets/img/ad104k-cap-06-instance.png){fig-alt="KLayout with the Instance tool active. In the Tool Options panel, the Instance tab shows Library Local (no library) and Cell sky130_fd_sc_hd__tapvpwrvgnd_1. In the drawing, the outline of the tap cell follows the pointer at the left end of the capstone's row of cells."}

*The Instance tool in the capstone, about to place a tap cell at the left end of the row.*

To put an instance at an exact spot, select it and press `Q`: `Object Properties` shows the
instance's cell and the position of its origin, which you can type. A cell that isn't in your
file yet, such as the foundry's tap cell, comes in with
`File → Import → Other Files Into Current` and the import mode
`Extra cells - Import as extra cells`, which adds the cell to the file without placing it; the
capstone's [Part 5](../labs/capstone-place-and-route-overview.md#part-5-add-the-tap-cells) does
this.

A file with instances opens with each instance drawn as a frame with its cell's name in it.
Press `Shift+F` (`Display → Full Hierarchy`) to draw everything inside them. To look inside one
instance on its own, select it and press `E` (`Display → Descend Into`); `Ctrl+E` goes back up.
The `Cells` panel on the left shows the hierarchy as a tree, with your top cell at the root.

An instance refers to its cell rather than copying the cell's shapes. Because every instance of
`my_inv` in a file refers to the one `my_inv` in that file, editing that cell changes all of
them. That's the reason to use instances, and it's also why Lab 04's blocks are only a few
shapes of their own.

KLayout doesn't show instance names, and LVS ignores them. In the netlist Magic extracts, each
instance appears as `X` followed by a name Magic gives it, such as `Xinv1` and `Xinv2` in Lab 04's
reference buffer.

## PCells

A **PCell** is an instance of a cell that a program draws from the parameters you give it. The
klayout-magic-pcells plugin adds the `sky130_magic` library of them, and it has Magic's own
device generators draw each one, so a transistor from `sky130_magic` is the transistor Magic's
device dialog would make. You place one with the Instance tool like any other cell, with
`sky130_magic` as the library and the device as the cell, and set its width, length and the
rest on the `PCell` tab. [Drawing in KLayout](drawing-in-klayout.md#instances-and-pcells) has
the details, and Lab 04 builds an inverter from two of them.

## Abutment

Both of Lab 04's cells, `my_inv` and `my_nand2`, are **6.00 µm tall**, with their VGND rail at
y = 0.00–0.40 and their VPWR rail at y = 5.60–6.00. When you put the second cell at an x equal
to the width of the first, the two cells touch edge to edge, and:

- the two VGND rails become one continuous strip,
- the two VPWR rails become one continuous strip,
- the wells touch and merge,
- and the second cell has power without you drawing anything.

That is what makes a cell a **standard cell**: it keeps to a fixed height and fixed rail
positions, so that placing cells is just arithmetic.

The foundry's library keeps to a height of 2.72 µm and a site width of 0.46 µm, so every cell in
it is a multiple of 0.46 µm wide. The capstone's four cells sit at x = 0, 7.36, 9.66 and 11.96,
each one the running total of the widths of the cells before it, so their rails line up with
nothing more drawn.

## Hierarchy

In outline, Lab 04's buffer is two instances of `my_inv`, `inv1` at x = 0 and `inv2` at x = 3 µm,
one li wire from `inv1`'s output to `inv2`'s input, and four pins: A, X, VGND and VPWR, each a
text over a pin box. When you extract the reference buffer, `buf_ref`, you get this netlist:

```spice
.subckt buf_ref A X VGND VPWR
Xinv1 A inv2/A VPWR VGND my_inv
Xinv2 inv2/A X VPWR VGND my_inv
.ends
```

At this level there are two instances and the net between them, and no devices at all. The
devices are inside `my_inv`, which is written out separately in the same file. netgen compares
hierarchically, so in one run it checks that the buffer is two `my_inv` in series *and* that
`my_inv` is the inverter it's supposed to be.

The AND gate uses the same idea with a different pair of cells, `my_nand2` feeding `my_inv`. An
AND gate has six transistors, and you don't draw any of them.

## Three common mistakes

**1. A pin needs its text and its pin box in the top cell.**

Say you have placed two inverters, and you want the block's input `A` on `inv1`'s input. The
inverter has a text `A` of its own, but that names a net inside `my_inv`, not a port of your
block. Your block gets a port only from a text on `li1.label` with a box on `li1.pin` under it,
both drawn in the block's top cell
([Drawing in KLayout](drawing-in-klayout.md#texts-and-pin-boxes)). They may sit on top of the
inverter's own li, which is the same net. The same holds for VGND and VPWR on the rails: without
a text and a pin box of the block's own on each, the block comes out of extraction with no
supply ports, and netgen reports a pin-matching failure on a block that is otherwise perfect.

**2. The layers above a cell are not always empty.**

`and2_0` and `buf_1` contain metal1 only in their rails, but the flip-flop `dfxtp_1` also has
internal metal1 straps at y = 1.415–1.645 and 1.755–1.985, running most of its width. If you
route metal1 across the flip-flop without knowing that, you get `met1.2` spacing violations from
geometry you didn't draw.

That's why real routers carry a blockage map for every cell, and it's also why the capstone's `D`
pin takes its via at an unexpected place. Before you route over a cell, look at the metal1 it
already has: show only `met1.drawing` and press `Shift+F`. The capstone has you do this.

**3. A GDS file holds its own copy of every cell it uses.**

An instance refers to a cell *in the same file*. Lab 04's `gds/my_buf.gds` and
`gds/my_and2.gds` each hold a `my_inv` of their own, and Lab 03's `gds/my_inv.gds` holds a third.
Changing one of them changes nothing in the others, so fix a cell in the file you are going to
check.

## What a place-and-route tool does

Placement and routing were the first parts of layout to be automated, and they are the most
thoroughly automated, because the job is enormous and it's arithmetic. In a real flow,

1. synthesis picks a cell for each gate in the netlist, choosing drive strengths,
2. the place-and-route tool finds legal positions in rows for every one of them,
3. inserts tap cells and filler,
4. routes hundreds of thousands of nets on five metal layers,
5. and then checks its own work with the same DRC and LVS you are running.

In [DD103](https://uoftasic.com/dd103/) that whole flow runs in **about a minute** on a small
design, and DD103's own pages time it at 57 s for the vending machine and 59 s for the elevator.
Placing four cells and routing three wires by hand in the capstone is no substitute for that
tool, but it does show you what the tool's output is a picture of.
