# DRC error decoder

This page lists every DRC rule you can run into in this course, with what each one protects and
what to change in your layout when Magic reports it, in KLayout's Marker Database Browser after
`Magic → Run Magic DRC...` or in `make`'s output. The names are Magic's, as both show them. The
values come from `$PDK_ROOT/sky130A/libs.tech/magic/sky130A.tech` on the pinned workbench image,
so you can `grep` for any rule name in that file and read the line yourself. The last two tables
list the rules that Magic's DRC doesn't check and the menu entry that does.

Several messages include the words **"in one direction"**. That means you pick an axis, x or y, and on
that axis the surrounding layer has to extend past the inner one by at least the given amount on
**both** sides. The other axis doesn't matter, so a shape that is generous vertically and flush
horizontally still passes.

## Contacts (`licon`)

| Message | Value | What to do |
|---|---|---|
| `... contact width < 0.17um (licon.1)` | 0.17 | A cut is **exactly** 0.17 × 0.17 µm, so draw each `licon1.drawing` box that size; for more than one cut, draw several, with gaps between them. |
| `Diffusion contact spacing < 0.17um (licon.2)` | 0.17 | Two cuts are too close together. Move one of them. |
| `N-diffusion overlap of N-diffusion contact < 0.06um in one direction (licon.5c)` | 0.06 | The plain diffusion has to extend past the contact. Widen the diffusion, or move the contact inward. |
| `N-tap overlap of N-tap contact < 0.12um in one direction (licon.7)` | 0.12 | This is the same rule for taps, and the margin is twice as big. |
| `poly overlap of poly contact < 0.05um (licon.8)` | 0.05 | You've landed a contact on a bare gate stripe, or on a pad too small for it. A 0.15 µm poly stripe is too narrow to hold a 0.17 µm cut, so draw a wider poly landing pad for the contact. |
| `poly overlap of poly contact < 0.08um in one direction (licon.8a)` | 0.08 | This is the directional half of the same rule, and it usually fires together with `licon.8`. |
| `Diffusion contact to gate < 0.055um (licon.11)` | 0.055 | A source or drain contact is too close to the poly. Move it away from the gate; on KLayout's 0.01 µm grid that means at least 0.06 µm. The tech file also has a `licon.11` for the transistor layers inside the foundry's own cells, `Diffusion contact to standard cell gate < 0.05um`. |
| `poly contact spacing to diffusion < 0.19um (licon.14)` | 0.19 | The contact on the poly landing pad is too near the diffusion. Move the pad out into the gap between the two diffusions. |
| `All taps must be contacted (licon.16)` | — | **Full rule set only**, and on the pinned image it never fires (see [Full rule set only](#full-rule-set-only) below). A tap with no contact on it isn't connected to anything, so it does nothing. |

## Local interconnect (`li`)

| Message | Value | What to do |
|---|---|---|
| `Local interconnect width < 0.17um (li.1)` | 0.17 | The wire is thinner than the process can print. Widen it. |
| `Local interconnect spacing < 0.17um (li.3)` | 0.17 | Two li shapes on different nets are too close together. Move one of them, or make it narrower. |
| `Local interconnect overlap of ... contact < 0.08um in one direction (li.5)` | 0.08 | The li has to overhang the cut under it. Make the `li1.drawing` box a bit bigger than you need, with the cut well inside it. |
| `Local interconnect minimum area < 0.0561um^2 (li.6)` | 0.0561 | The patch is too small to survive processing. The smallest legal rectangle is 0.17 × 0.33 µm. |

## Metal1 and its via (`met1`, `mcon`, `via`)

| Message | Value | What to do |
|---|---|---|
| `mcon.width < 0.17um (mcon.1)` | 0.17 | An mcon is exactly 0.17 µm square, like every other cut. |
| `mcon.spacing < 0.19um (mcon.2)` | 0.19 | Two mcons are too close together. |
| `Metal1 width < 0.14um (met1.1)` | 0.14 | Widen the wire. |
| `Metal1 spacing < 0.14um (met1.2)` | 0.14 | **This is the most common routing error.** It's usually a signal wire too near a supply rail, or too near metal1 inside a cell. In the capstone's row of foundry cells the legal band between the rails runs from y = 0.38 to 2.34 µm. |
| `Metal1 overlap of local interconnect contact < 0.03um (met1.4)` | 0.03 | The metal1 pad has to cover the mcon on every side. |
| `Metal1 overlap of local interconnect contact < 0.06um in one direction (met1.5)` | 0.06 | On top of `met1.4`, the pad has to extend 0.06 µm past the mcon on both sides of one axis. A 0.29 µm pad around a 0.17 µm cut does it. |
| `Metal1 minimum area < 0.083um^2 (met1.6)` | 0.083 | The pad meets the enclosure rules but is still too small overall. A 0.29 × 0.29 µm pad is 0.0841 µm², which is just enough. |
| `Via1 width < 0.26um (via.1a + 2 * via.4a)` | 0.26 | A drawn via1 tile has to be at least 0.26 µm wide, which makes it bigger than an mcon. |
| `Metal2 width < 0.14um (met2.1)` / `spacing (met2.2)` | 0.14 | Metal2 has the same width and spacing as metal1. |

## Diffusion and poly

| Message | Value | What to do |
|---|---|---|
| `Diffusion width < 0.15um (diff/tap.1)` | 0.15 | Your W is below the minimum. |
| `Diffusion spacing < 0.27um (diff/tap.3)` | 0.27 | Two diffusion strips are too close together. This is the rule that decides how tall a cell has to be. |
| `poly width < 0.15um (poly.1a)` | 0.15 | Your L is below the minimum, which in SKY130 is 0.15 µm. |
| `poly spacing < 0.21um (poly.2)` | 0.21 | Two gates are too close together. This rule sets the pitch of a series stack. |
| `poly spacing to Diffusion < 0.075um (poly.4)` | 0.075 | A poly landing pad is crowding a diffusion that it isn't meant to be a gate for. |
| `N-Diffusion overhang of nFET < 0.25um (poly.7)` | 0.25 | The diffusion has to extend past the gate on both sides, because that is where the source and drain are. |
| `poly overhang of transistor < 0.13um (poly.8)` | 0.13 | The gate stripe has to run past the edge of the diffusion, or the channel leaks round the end of the gate. |

## Wells and taps

| Message | Value | What to do |
|---|---|---|
| `N-well width < 0.84um (nwell.1)` | 0.84 | |
| `N-well spacing < 1.27um (nwell.2a)` | 1.27 | Two separate wells have to be far apart. Wells that touch are fine, because they merge into one. |
| `N-well overlap of P-Diffusion < 0.18um (diff/tap.8)` | 0.18 | The well has to extend past the PMOS diffusion all the way round. |
| `N-Diffusion spacing to N-well < 0.34um (diff/tap.9)` | 0.34 | Your NMOS is too close to the well above it. |
| `P-tap spacing to N-well < 0.13um (diff/tap.11)` | 0.13 | |
| `N-tap minimum area < 0.07011um^2 (nsd.10b)` | 0.07011 | The tap strip is too small to be worth making. |

## Full rule set only

The default rule set, `drc(fast)`, doesn't check these four rules; `drc(full)` does.
[The full DRC rule set](../guide/the-rule-set-you-are-not-running.md) explains why they matter
and how to run them.

| Message | What to do |
|---|---|
| `All nwells must contain metal-connected N+ taps (nwell.4)` | Your n-well is floating. Connect it to VPWR with an n-tap (`tap.drawing` under `nsdm`), a `licon1` cut, li and an `mcon`, or put a `tapvpwrvgnd` cell in the row. |
| `All taps must be contacted (licon.16)` | This rule is meant for a tap diffusion with no contact on it, but on the pinned image it never fires, even on exactly that mistake. Lab 02's `drc_05` has an n-tap with no contact, and the full rule set reports `nwell.4` and `LU.3` for it instead. If you see those two, check that every tap has its contact. |
| `N-diff distance to P-tap must be < 15.0um (LU.2)` | This rule guards against latch-up. Every NMOS needs a substrate tap somewhere within 15 µm of it. |
| `P-diff distance to N-tap must be < 15.0um (LU.3)` | This is the same latch-up rule for the other polarity. |

The foundry's own standard cells fail three of these rules when you check a single cell on its own.
That's on purpose, because in a real row the taps come from a separate cell.

## Layers Magic's DRC doesn't check

Magic works out the implants and `npc` for itself when it reads your GDS file, and uses `hvtp`
only to decide which kind of PMOS a gate is, so its DRC has no rule for how far the ones you drew
reach. `Magic → Check generated layers` checks them instead,
and its F1 items name the rule at the end, such as `The rule is n/psdm.5a`. The item also gives
the box Magic would draw, so you can see exactly what to cover.

| Rule | Value | What to do |
|---|---|---|
| `n/psdm.5a` | 0.125 | The `nsdm` (or `psdm`) box has to reach past the n-diffusion (or p-diffusion) by 0.125 µm on every side. Make it bigger. |
| `n/psdm.5b` | 0.125 | The same for the implant around a tap. The frames' taps come with their implants, so you meet this only on a tap you draw. |
| `licon.15` | 0.10 | The `npc` box has to reach past the poly contact's cut by 0.10 µm on every side. |
| `hvtp.3` | 0.18 | The `hvtp` box has to reach past the PMOS gate by 0.18 µm on every side. Magic's tech file uses the name `hvtp.4` for something else, the spacing between a PMOS and `hvtp`. |

Two more mistakes with these layers show up as other items:

| What Check generated layers says | What to do |
|---|---|
| `F2 gate`: Magic reads an NMOS gate as `sky130_fd_pr__pfet_01v8`, because it has no `nsdm` over its diffusion | Draw the `nsdm` box over the n-diffusion, 0.125 µm past it. Run Magic DRC also shows well errors on this transistor until you do. |
| `F3 licon1.drawing`: Magic drops a cut | The cut has no li over it, or the diffusion under it has no implant. Draw the missing box; the item says which. |

A PMOS with no `hvtp` at all gives no item, because it is a correct regular-threshold PMOS. LVS
finds it: netgen reports `sky130_fd_pr__pfet_01v8` in the layout where the schematic has
`sky130_fd_pr__pfet_01v8_hvt`.

## Ports

| What you see | What to do |
|---|---|
| `Top level cell failed pin matching` from netgen, and a `P2` item from `Magic → Check ports`: a text "names a net in Magic but makes no port" | Draw a pin box under the text, on the matching `.pin` layer: `li1.pin - 67/16` under an `li1.label` text, `met1.pin - 68/16` under a `met1.label` text. |

## Looking up a rule yourself

In KLayout, run `Magic → Run Magic DRC...`, open `By Category` and `Magic DRC` in the Marker
Database Browser, and click a marker under the rule. The Info pane gives Magic's message, which
you can find in the tables above, the rule sets that have the rule, and the line of Magic's
technology file that checks it, such as `Tech file sky130A.tech:4549: surround pc/a
*poly,mrp1,xhrpoly,uhrpoly 0.08 um` for `licon.8a`.
[Reading DRC errors](../guide/drc-is-a-conversation.md#reading-drc-in-klayout) shows the browser.

To read a rule's value in the technology file, `grep` for its name:

```bash
grep -n 'met1.5' $PDK_ROOT/sky130A/libs.tech/magic/sky130A.tech
```

The numbers in that file are in nanometres, so `140` means 0.14 µm. The final authority
is SkyWater's published rule deck. Magic's tech file is one implementation of that deck, and
occasionally it's more conservative than the deck itself.
