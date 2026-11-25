# Routing by hand

The capstone asks you to route only three nets, but three are enough to run into every basic
idea in interconnect. This page explains those ideas, and you route the nets yourself in the
[capstone](../labs/capstone-place-and-route-overview.md).

![Four cells and three wires](../assets/img/ad104k-g-datapath.png){fig-alt="The capstone's reference block in KLayout on a black background: a long row between two blue metal1 rails labelled VPWR and VGND. Thin orange frames divide the row into cells, each with its long name in orange, overlapping. Between the rails are a few blue metal1 shapes with hatched squares at their ends, and small purple squares labelled CLK, D, A, B and Y."}

*The capstone's reference block as KLayout opens it, with the subcells drawn only as orange
frames with their names, so the block's own shapes are the only real geometry on screen. Left to
right: a tap cell, the flip-flop, two AND gates, the buffer, and another tap. The blue metal1
shapes with hatched `mcon` squares at their ends are the three routed nets, and the small purple
boxes are the block's pins; this reference also has two metal1 rails of its own.*

## The layer stack as a routing problem

You can't connect just any layer to any other. The layers form a single ladder, and a
connection can only step from one rung to the next through the contact or via between them:

![The ladder, with the contact or via that joins each pair of rungs.](../assets/img/ad104-routing-layer-ladder.svg){width=296 fig-alt="A block diagram of the layer ladder, drawn upright with the silicon at the bottom. At the bottom, a box labelled poly and a box labelled diffusion each connect upwards through a line labelled licon1, and the two lines join and run up to a box labelled li1. From li1 a chain runs upwards: a line labelled mcon to a box labelled met1, a line labelled via1 to met2, a line labelled via2 to met3, and then a line that ends in three dots."}

Each of those contacts and vias is a plug of a fixed size, and each plug has enclosure rules for
the layers on both sides of it. So a connection from a cell pin to a wire two microns away is
built in four steps:

1. an `mcon` on the pin (li1 → metal1), exactly 0.17 µm square
2. a metal1 pad around it, surrounding the cut by 0.03 µm everywhere and by 0.06 µm on both
   sides of one axis (`met1.4`, `met1.5`)
3. metal1 from that pad to the next one
4. another pad and another `mcon` at the far end

The capstone's pads are 0.29 µm wide around a 0.17 µm cut, which leaves 0.06 µm on each side.
That satisfies `met1.5` along the x axis, and it's the smallest width that does.

## Which layer to route on

**li1** is the layer the cells' own pins are drawn on, so a wire on li needs no via at either
end. The price is resistance: li1 is about **12.8 Ω per square**, against **0.125** for metal1,
which makes it about a hundred times worse. Use it only for a wire short enough that you can see
both ends. Lab 04's blocks route on li for that reason: the wire there is 2.4 µm long, so saving
the vias is worth more than the extra resistance costs.

**metal1** is where ordinary local routing goes. Of the cells in the capstone, all but one use
metal1 only for their rails, so the band between the rails is free space above every cell
**except the flip-flop**, which has internal metal1 straps of its own.

**metal2 and up** aren't used by `sky130_fd_sc_hd` at all, so if you need to cross the row, go up
to them.

## The routing band

The rails occupy y = −0.24 to 0.24 and y = 2.48 to 2.96, and two metal1 shapes have to be at
least 0.14 µm apart. So any metal1 wire that isn't part of the supply has to stay between:

```
y = 0.38   and   y = 2.34
```

That leaves 1.96 µm of vertical space, shared by every signal in the row. It's enough for the
capstone, but not for a real block, which is why routers alternate directions.

## Why routers alternate directions

The convention is that each metal layer runs in one direction only, and the layers take turns.
In SKY130 the standard-cell library's technology LEF, `sky130_fd_sc_hd__nom.tlef`, sets metal1
horizontal, metal2 vertical, metal3 horizontal, and so on up to metal5. Metal1 runs the same way
as the supply rails in your row.

That can look like bureaucracy, but it's the only thing that makes routing tractable. Two wires
on the same layer going the same way compete for the same track, while two wires on adjacent
layers at right angles can cross without interacting. Once every layer has a direction, the
question "is there room?" stops being about arbitrary geometry and becomes a question about a
grid of tracks, which a computer can answer.

All three of your nets go on metal1, which breaks the rule, but with only three nets you can
afford to. While you route them, notice that you can keep the whole picture in your head, and
that somewhere around ten nets you no longer could.

## Metal already inside a cell

Before you run metal1 across a cell, check what metal1 the cell already has. In KLayout,
right-click `met1.drawing - 68/20` in the Layers panel, choose `Show Only Selected`, and press
`Shift+F` so the cells are drawn in full. Only metal1 is left on screen, so the metal1 inside each
cell stands out:

![The left end of the capstone's row with only metal1 shown.](../assets/img/ad104k-cap-02-met1-only.png){fig-alt="KLayout with only met1.drawing shown, zoomed on the left of the capstone's row: the two rails at the top and bottom, the flip-flop's two horizontal metal1 straps between them, and a ruler across the upper strap's left end."}

*From the capstone's Part 2: the rails, and the flip-flop's two internal straps between them.*

`and2_0` and `buf_1` have metal1 only in their rails. The flip-flop, `dfxtp_1`, also has two long
horizontal straps across the middle of the cell. Those straps are why the capstone's `D`
connection can't put its via at the D label: a pad there would sit 0.07 µm from a strap, which
breaks `met1.2`.

The D pin's li shape extends down to y = 0.715, clear of the straps, so the via goes down there
instead. **Finding another place on the same pin to land** is the routing move you'll use most
often, and once you've done it by hand you'll know what the tool is doing when it does the same
thing.

## Pin shapes

A cell's pin is a rectangle of li, and often it's several rectangles in different places, all on
the same net. `buf_1`, for example, publishes its output `X` at three different heights. Any of
them is a legal place to land, so pick the one your wire can reach.

In the foundry's cells each pin rectangle has a box on `li1.pin - 67/16` over it, with the pin's
name on `li1.label - 67/5`. To find a pin on screen, show only those two layers and the ones you
route with, press `Shift+F` so the cells' shapes are drawn, and zoom in on the name. To read the
pin box's corner, press `R` for the Box tool and point at the corner: object snap pulls the
pointer onto it, and the status bar's `xy` gives its position. That same snap is what puts your
`mcon` exactly on the pin.

The positions are the cell's own plus the x the cell was placed at. `and2_0`'s output `X`, for
example, covers x = 1.985–2.155 and y = 2.125–2.295 in the cell's own coordinates, so in the
capstone's first AND gate, placed at x = 7.36, it covers x = 9.345–9.515. The foundry draws on a
0.005 µm grid, finer than KLayout's 0.01 µm, which is why those numbers end in 5.

## The routing loop

The capstone turns this page into a step-by-step procedure: find both pins on screen, put an
`mcon` and a pad on each, join them inside the band, and then check your work. You need two
checks, because they catch different mistakes. DRC, run under both rule sets (see
[The full DRC rule set](the-rule-set-you-are-not-running.md)), catches spacing and enclosure
errors and missing tap cells, and LVS catches a wire that doesn't quite land on its pin.
