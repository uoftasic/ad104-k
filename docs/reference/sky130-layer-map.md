# SKY130 layer map

This page lists the layers this course uses, from the bottom of the stack to the top. For each
one it gives the name KLayout's Layers panel shows, the GDS layer and datatype, and what the
layer physically is.

A row in the Layers panel reads `diff.drawing - 65/20 - 65/20`: the layer's name (`diff`), its
purpose (`drawing`), and its GDS numbers as `layer/datatype`. The numbers are what the GDS file
actually stores; the names come from the sky130A technology that `klayout -n sky130A` applies.
The sheet resistances are the `resist` lines in `$PDK_ROOT/sky130A/libs.tech/magic/sky130A.tech`,
converted from milliohms to ohms per square.

| Layers panel | GDS | Physically | Sheet R |
|---|---|---|---|
| `nwell.drawing` | 64/20 | an n-type tub in the p-substrate | 950 Ω/□ |
| `pwell.drawing` | 64/44 (marker) | the p-substrate itself. SKY130 has no p-well mask, so Magic draws a p-well only as a marker that lets it reason about the body, and the marker doesn't become a real layer. You don't draw it | 4400 Ω/□ |
| `diff.drawing` under `nsdm.drawing` | 65/20 + 93/44 | n+ silicon at the surface: an NMOS source or drain | 120 Ω/□ |
| `diff.drawing` under `psdm.drawing` | 65/20 + 94/20 | p+ silicon at the surface: a PMOS source or drain | 197 Ω/□ |
| `tap.drawing` under `nsdm.drawing` | 65/44 + 93/44 | n+ silicon **inside the n-well**: a handle on the well | 120 Ω/□ |
| `tap.drawing` under `psdm.drawing` | 65/44 + 94/20 | p+ silicon in the substrate: a handle on the substrate | 197 Ω/□ |
| `poly.drawing` | 66/20 | polysilicon on the thin gate oxide | 48.2 Ω/□ |
| `hvtp.drawing` | 78/44 | the HVTP implant, which makes a PMOS high-threshold | — |
| `licon1.drawing` | 66/44 | a tungsten plug from silicon or poly up to li | — |
| `npc.drawing` | 95/20 | the nitride cut that every plug on poly needs | — |
| `li1.drawing` | 67/20 | local interconnect | **12.8 Ω/□** |
| `mcon.drawing` | 67/44 | plug from li to metal1 | — |
| `met1.drawing` | 68/20 | metal1 | **0.125 Ω/□** |
| `via1` | 68/44 | plug from metal1 to metal2 | — |
| `met2` | 69/20 | metal2 | 0.125 Ω/□ |
| `via2` / `met3` | 69/44 / 70/20 | and upward, to metal5 | |

The course's cells use no layer above metal1, so the last three rows give the PDK's names rather
than the Layers panel's.

Texts and pin boxes sit on layers of their own, with the same layer number and another purpose:

| Layers panel | GDS | What a shape on it is |
|---|---|---|
| `li1.label` | 67/5 | a text naming a net on li |
| `li1.pin` | 67/16 | a pin box on li, which makes the named net a port |
| `met1.label` | 68/5 | a text naming a net on metal1 |
| `met1.pin` | 68/16 | a pin box on metal1 |

![KLayout's Layers panel for the foundry's inverter, widened.](../assets/img/ad104k-l01-02-layers.png){fig-alt="KLayout's Layers panel, widened so that each row shows a colour swatch and a full name: pwell.pin - 122/16, pwell.label - 64/59, nwell.drawing - 64/20, nwell.pin - 64/16, nwell.label - 64/5, diff.drawing - 65/20, psdm.drawing - 94/20, nsdm.drawing - 93/44, poly.drawing - 66/20, hvtp.drawing - 78/44, licon1.drawing - 66/44, npc.drawing - 95/20, li1.drawing - 67/20, li1.pin - 67/16, li1.label - 67/5, mcon.drawing - 67/44, met1.drawing - 68/20, met1.pin - 68/16, met1.label - 68/5, areaid.standardc - 81/4, text.drawing - 83/44 and boundary - 236/0."}

*The Layers panel for `sky130_fd_sc_hd__inv_1`, from Lab 01. It lists only the layers that have
shapes in the cell. The foundry's cell also has layers the course doesn't draw, such as
`areaid.standardc` and `boundary`, which mark the cell's outline.*

## Reading the table

**Diffusion and tap are the same GDS layer.** `diff` is 65/20 and `tap` is 65/44, so they
share one mask and differ only in datatype. Whether a piece of either one is n-type or p-type
depends on which implant (`nsdm` 93/44 or `psdm` 94/20) covers it. Physically, a p-tap and a
p-diffusion are identical, and they differ only in where they sit: the tap in the substrate, the
diffusion in an n-well. That's why the tap rules and the diffusion rules look so similar.

**li is a hundred times more resistive than metal1.** Its sheet resistance is 12.8 Ω/□, against
0.125 Ω/□ for metal1. A 10 µm li wire 0.17 µm wide is 59 squares long, so it has about
**750 Ω** of resistance, while the same wire in metal1 has 7 Ω. That's why li is called *local*
interconnect: it gets you from a transistor to the wire, and it isn't meant to be used as the
wire itself.

**Poly is a poor conductor.** Its sheet resistance is 48.2 Ω/□. Poly is the gate, and you can use
it as a short wire inside a cell, but it is never used for routing.

## The contact ladder

There is exactly one legal route from the silicon up to the metal, with the GDS numbers in
parentheses:

![The contact ladder, with each layer's GDS number in parentheses.](../assets/img/ad104-layer-map-contact-ladder.svg){width=254 fig-alt="A block diagram of the contact ladder, drawn upright with the silicon at the bottom. At the bottom, a box labelled poly and a box labelled diff join into one line labelled licon1 (66/44), which runs up to a box labelled li1 (67/20). Above that a line labelled mcon (67/44) runs up to a box labelled met1 (68/20), a line labelled via1 runs up to a box labelled met2, and a last line ends in three dots."}

That means you can't connect poly straight to metal1, or diffusion straight to metal2; you go up
one step at a time. Every step is a plug of a fixed size, with enclosure rules at both ends.

## Implants and the other layers you draw

`nsdm` (93/44) and `psdm` (94/20) decide whether a piece of active silicon is n+ or p+. Magic
generates them when it writes GDS, so in Magic you never draw them. In KLayout you draw them,
each as a box 0.125 µm past the diffusion or tap it covers on every side (`n/psdm.5a`,
`n/psdm.5b`). You'll still see them named in Magic's DRC messages as well:

```
NSDM width < 0.40um (diff/tap.5)
```

The same goes for `npc` (95/20), 0.10 µm past every poly contact's cut (`licon.15`), and for
`hvtp` (78/44), 0.18 µm past a PMOS gate (`hvtp.3`), which is the only layer that says which
threshold flavour you want for a PMOS. `Magic → Check generated layers` compares the ones you
drew with what Magic would draw
([Drawing in KLayout](../guide/drawing-in-klayout.md#the-layers-of-a-hand-drawn-cell)).

The foundry's cells record hand-tuned implant shapes, which Magic's automatic generation would
not have produced, in the `MASKHINTS_NSDM` properties of their `.mag` files in the PDK.

## Layers in KLayout

Start KLayout from a terminal with the technology and the file:

```bash
klayout -e -n sky130A yourfile.gds
```

The Layers panel on the right lists the layers that have shapes, with their names and numbers.
Right-click a layer and choose `Show Only Selected` to see it on its own, and `Show All` to bring
the others back. The fastest way to see the standard-cell rows underneath a routed block is to
hide every layer above `met1`.
