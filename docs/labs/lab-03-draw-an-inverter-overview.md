# Lab 03: Draw an inverter

AD103's capstone was a CMOS inverter that you could simulate. In this lab you draw the same
circuit as geometry in KLayout, box by box: two transistors sharing one gate, clean under both of
Magic's DRC rule sets (the default one and the full one you met in Labs 01 and 02), with every implant
where Magic would put it, and checked by netgen to be the circuit you meant.

Package: [`labs/lab-03-draw-an-inverter/`](https://github.com/uoftasic/ad104-k/tree/main/labs/lab-03-draw-an-inverter)

## Before you start

- Finish [Lab 02](../labs/lab-02-break-it-on-purpose-overview.md). This lab uses the KLayout
  actions Labs 01 and 02 showed you and doesn't explain them again: the Layers panel and its
  Show Only Selected, the ruler (`K`), Object Properties (`Q`), the Box tool with a typed size
  (Lab 02, Part 6), `File → Save`, and the Magic menu's `Run Magic DRC...`, `LVS with netgen...`
  and `Extract with Magic...`. What's new here gets a picture: Hide Empty Layers, a large box
  drawn with a typed size, `Check generated layers`, the Text tool and `Check ports`.
- Read [Stick diagrams](../guide/stick-diagrams.md), [Extraction](../guide/extraction-is-reverse-engineering.md)
  and [Layout versus schematic (LVS)](../guide/lvs-asks-a-different-question.md). You'll use
  [Drawing in KLayout](../guide/drawing-in-klayout.md) constantly.
- Have paper and a pen for Part 1.

**Time:** about 3.5 hours, an estimate. Each `make` takes about a second.

**The sizes:** Wn = 0.65 µm, Wp = 1.00 µm, L = 0.15 µm. These are exactly the
numbers in `sky130_fd_sc_hd__inv_1`, which you read in Lab 01. In
[Lab 05](../labs/lab-05-what-it-costs-overview.md) you put an inverter drawn this way next to the
foundry's and measure the difference, and because the transistors are identical, the only thing
left to compare is the way each cell is drawn. L = 0.15 µm is the SKY130 minimum (`poly.1a`), but
your cell will still be nearly five times the foundry's area, because area depends on how tightly
the shapes are packed rather than on $L$, and the frame you draw in is 3.00 × 6.00 µm.

**Coordinates:** you choose them. Each drawing part has a table of what its shapes must
achieve: a size, the rules they must meet, and where they sit relative to shapes already on the
screen. Because you choose the corners, your cell won't match anyone else's exactly, so the
checks on this page show verdicts, device lines and rule names rather than error counts. The
package also has a reference cell, `solutions/inv_ref.gds`, drawn to the same tables. Part 4's
table quotes one of its numbers for comparison, Part 9 prints its netlist, and Lab 05 measures it.

**Every layer is yours.** Magic, which `make` and the Magic menu run on your file, works out the
implants, the contact cuts and the li round each contact when it writes a layout as GDS. KLayout
draws only the shapes you draw, on the layer you pick, so you draw every mask layer yourself,
each as a box on its own layer:

| Layer in the Layers panel | What it is | Part |
|---|---|---|
| `diff.drawing - 65/20` | diffusion, for both transistors | 3 |
| `nsdm.drawing - 93/44`, `psdm.drawing - 94/20` | the n+ and p+ implants that make a diffusion n-type or p-type | 3 |
| `poly.drawing - 66/20` | the gate, and the gate contact's landing pad | 4, 5 |
| `licon1.drawing - 66/44` | contact cuts, from diffusion or poly up to li | 5 |
| `npc.drawing - 95/20` | the nitride cut every poly contact needs | 5 |
| `li1.drawing - 67/20` | local interconnect, the wiring | 6 |
| `li1.label - 67/5`, `li1.pin - 67/16` | a text that names a net, and the box under it that makes it a port | 7 |
| `hvtp.drawing - 78/44` | the implant that makes the PMOS the high-Vt flavour | 8 |

The frame already has the n-well, the two taps with their implants, contacts and li, and the two
metal1 rails. The names are KLayout's for the sky130 layers; the number after each is the GDS
layer and datatype.

## Part 1: Sketch it on paper

What goes where, before any dimensions?

1. Draw the inverter stick diagram from [Stick diagrams](../guide/stick-diagrams.md) **from memory**,
   not copied: PMOS above, NMOS below, one vertical poly stripe crossing both.
2. Mark **where the two well taps go** and which rail each one connects to. The guide page's
   sketch leaves them out, and leaving them out is also the most common bug in a first layout,
   so drawing them by hand once is cheap insurance.
3. Decide which side of the cell the input is on and which side the output is on, and why.
   Parts 5 and 6 show where this lab's cell puts them.

The whole sketch takes about ninety seconds.

**You should see** a sketch with both taps marked, the output on one side and the input on the
gate.

## Part 2: Start from the frame

What does the frame already give you, and what is missing?

1. Go into the lab package and lay down the frame. The commands start from the course folder,
   `/foss/designs/modules/ad104-k`, where `mod ad104-k` puts you in a new terminal:

   ```bash
   cd labs/lab-03-draw-an-inverter
   make scaffold
   ```

   `make scaffold` **throws away whatever is in `gds/my_inv.gds`** and starts again from the
   frame, so use it now, and after this only when you want to start over. Magic draws the frame
   and writes it as GDS, the format KLayout opens.

2. Open the cell in KLayout from the lab folder:

   ```bash
   klayout -e -n sky130A gds/my_inv.gds &
   ```

   Wait until the file name shows in the window title. Answer Yes if the `Tip` dialog asks about
   the cell hierarchy, then double-click the title bar to maximise the window.

3. The Layers panel cuts its names short. Drag the splitter between the drawing and the Layers
   panel to the left until you can read `nwell.drawing - 64/20 - 64/20`.

   ![The frame in KLayout, with the Layers panel widened. The bold rows are the layers the frame has shapes on.](../assets/img/ad104k-l03-01-frame.png){fig-alt="KLayout maximised on my_inv.gds: the n-well's green outline across the top half, a tap with its contact and li stub near the top and the bottom, a blue metal1 rail at the top labelled VPWR and one at the bottom labelled VGND, and the Layers panel on the right listing nwell, tap, psdm, nsdm, licon1, li1, mcon and met1 rows in bold."}

   The frame already contains:

   - the n-well (y = 3.00 to 6.00); below it is the p-type substrate, where the frame draws no
     layer
   - the two metal1 supply rails, each with its text (`VGND`, `VPWR`) and a pin box under it
   - both **well taps**, each with its implant, its contact and li up to the rail through `mcon`

   Compare that with your sketch. The taps you marked are already drawn and contacted, so this
   cell can't have the fault you fixed in Lab 02's `drc_05`, an n-well tap with no contact, and
   what's missing is the middle of the cell.

4. Read the frame's numbers off the screen; they are the anchors for the next parts. Right-click
   `tap.drawing - 65/44` in the Layers panel and choose Show Only Selected, click the lower tap
   (the p-tap) to select it, and press `Q`. Box Properties gives its corners:

   ```
   Lower left (x/y)   x = 0.40000   y = 0.35000
   Upper right (x/y)  x = 2.60000   y = 0.85000
   ```

   Read the n-tap at the top of the cell the same way: Part 3 needs its bottom edge. Then close
   the dialog with Cancel, and right-click in the Layers panel and choose Show All.

5. Run the checker in the terminal:

   ```bash
   make
   ```

   ```
     WHAT MAGIC FOUND IN gds/my_inv.gds

         transistors            0   (0 n, 0 p)

         ports                  VGND VPWR

         DRC, default rule set  0
         DRC, full rule set     0

         LVS                    Top level cell failed pin matching.

         layers check           F1 0, F2 0, F3 0, F4 0

   FAIL  No transistors at all. A transistor is the place where a poly stripe
         crosses a diffusion. If Magic sees no crossing, either the poly does
         not overlap the diffusion, or one of them is not the layer you think
         it is - check the layer name in the Layers panel before you draw:
         diff.drawing - 65/20 and poly.drawing - 66/20.
         ...
   ```

   `make` reads `gds/my_inv.gds` with Magic and runs Magic's DRC, Magic's extraction and netgen,
   as the Magic menu does, and then the `layers check`, which is the menu's
   `Check generated layers` (Part 3). It reports every failure in this lab like that, in words,
   naming the layer or the rule involved. Fix one thing at a time, and run `make` again after
   each fix.

**You should see** `FAIL` with "No transistors at all".

## Part 3: Draw the two diffusions and their implants

How big is each diffusion, what makes one n-type and the other p-type, and is a diffusion on its
own a transistor?

The shapes have to meet these targets. The rule values come from the
[DRC error decoder](../reference/drc-error-decoder.md).

| Shape (layer) | Must be | Rules it must meet |
|---|---|---|
| n-diffusion (`diff.drawing`) | 0.65 µm tall, because the height is W. Wide enough for a contact, the gate and a second contact: about 2.2 µm | at least 0.27 µm from the p-tap (`diff/tap.3`); at least 0.34 µm below the n-well (`diff/tap.9`) |
| p-diffusion (`diff.drawing`) | 1.00 µm tall, the same width, inside the n-well | the n-well past it by at least 0.18 µm (`diff/tap.8`); at least 0.27 µm from the n-tap (`diff/tap.3`) |
| n+ implant (`nsdm.drawing`) | one box over the n-diffusion | past the n-diffusion by at least 0.125 µm on every side (`n/psdm.5a`) |
| p+ implant (`psdm.drawing`) | one box over the p-diffusion | past the p-diffusion by at least 0.125 µm on every side (`n/psdm.5a`) |

Line both diffusions up with the taps' left and right edges. Clicks snap to a 0.01 µm grid, so
an implant can't stop exactly 0.125 µm out; 0.13 µm meets the rule.

1. Most of these layers have no shapes yet, and the Layers panel hides empty layers. Right-click
   in the Layers panel and untick `Hide Empty Layers`. The panel now lists every sky130 layer;
   scroll it with the mouse wheel to find a layer.

   ![The Layers panel's right-click menu. Untick Hide Empty Layers to list the layers that have no shapes yet.](../assets/img/ad104k-l03-02-hide-empty.png){fig-alt="The context menu of KLayout's Layers panel, with entries from Select All to Paste, and Hide Empty Layers ticked half way down."}

2. Draw the n-diffusion with the Box tool and a typed size. Click `diff.drawing - 65/20` in the
   Layers panel. Move the pointer over the drawing and press `R` (the Box tool). Click where the
   n-diffusion's lower-left corner goes; the status bar's `xy` readout shows where the click
   landed. Press Tab: a `w:` field opens at the top left of the drawing. Type the width, press
   Tab, type the height in the `h:` field, and press Return. The box grows right and up from the
   corner you clicked.

   ![The Box tool after the corner click, with the width and height typed and Return not yet pressed.](../assets/img/ad104k-l03-03-box-typed.png){fig-alt="The top-left corner of KLayout's drawing, with a w: field reading 2.2 and an h: field reading 0.65, and the crosshair on the corner where the n-diffusion starts, above the p-tap."}

   KLayout snaps a click that lands a few pixels from an existing edge onto that edge. That is
   what you want when the corner is meant to sit on the edge, and it moves the corner when it
   isn't: a gate corner meant for 0.07 µm below the n+ implant's edge lands on that edge
   instead. Zoom in with the mouse wheel before you click a corner near another shape, and read
   `xy` before you press Tab. If a box comes out wrong, press `U` to undo it, or select it and
   fix its corners with `Q`.

3. Draw the p-diffusion the same way, then the two implant boxes on `nsdm.drawing - 93/44` and
   `psdm.drawing - 94/20`.

   ![The two diffusions in green, the n+ implant's red outline round the lower one and the p+ implant's purple outline round the upper one.](../assets/img/ad104k-l03-04-implants.png){fig-alt="The whole cell: a green n-diffusion above the p-tap inside a dotted red nsdm outline, and a green p-diffusion inside the n-well inside a purple psdm outline, both lined up with the taps."}

4. Check the implants: Magic → `Check generated layers`. It compares your implants with the ones
   Magic would draw for the same diffusions and transistors. Magic's DRC doesn't check implants
   (Part 4 says more), so this is the check for them. A message box gives the result:

   ```
   No generated-layer findings in my_inv.
   ```

   Press OK. The Marker Database Browser opens over the drawing, just below the menu bar, with
   the check's report, empty here. Close it with its Close button before you go back to the
   drawing. An implant that stops short is reported as an `F1` item that gives the box Magic
   would draw; Part 8 shows one.

5. Save: `File → Save`. KLayout writes `gds/my_inv.gds` at once, with no dialog, and the `[+]`
   in the window title goes. `make` reads the file, not the screen, and every `make` reports on
   the last version you saved, without saying so. From here on, **save before every `make`**.
   Don't press Ctrl+S: in this image it runs a library-manager plugin and doesn't save.
6. Before you run `make`, predict how many transistors it will find.

   <details>
   <summary>Answer</summary>

   None. A transistor is the place where a poly stripe crosses a diffusion, and there's no poly
   yet, so a diffusion on its own isn't a transistor.

   </details>

7. Run `make` in the terminal.

**You should see** still `transistors 0`, the same `FAIL` as in Part 2, and no layers finding:

```
      transistors            0   (0 n, 0 p)
      ...
      layers check           F1 0, F2 0, F3 0, F4 0
```

## Part 4: Draw the gate

Where does the stripe go, and what sets W and L?

| Shape (layer) | Must be | Rules it must meet |
|---|---|---|
| gate stripe (`poly.drawing - 66/20`) | 0.15 µm wide, because the width is L. One vertical stripe crossing both diffusions, with room on each side of it for a contact | past the edge of each diffusion by at least 0.13 µm (`poly.8`; the reference cell uses 0.25) |

A gate that stops inside the diffusion leaves a leakage path round its end, which is what
`poly.8` guards against.

1. Draw the stripe on `poly.drawing - 66/20` with the Box tool and a typed size. Its corner sits
   near the n+ implant's edge, so zoom in first.
2. Check it with Magic's DRC: Magic → `Run Magic DRC...`, with Style `drc(full)`, Mode
   `Flat: Magic's verdict on the flattened mask` and Area `Whole cell`, then OK. The message
   starts `No DRC errors in my_inv.` Close the browser.

   Magic's DRC checks your shapes against Magic's rules. It doesn't check how far an implant or
   `npc` reaches, and a PMOS with no `hvtp` is a legal device to it. The other entries of the
   Magic menu cover those:

   | Mistake | Reported by |
   |---|---|
   | spacing, width and enclosure of diffusion, poly, contacts and li | `Run Magic DRC...` |
   | an implant, `npc` or `hvtp` that stops short; a gate Magic reads as the other type | `Check generated layers` |
   | a text with no pin box under it | `Check ports` |
   | the wrong device or a missing port | `LVS with netgen...` |

   `make` runs all of them except `Check ports`, whose mistake LVS catches.

3. Save (`File → Save`), and run `make`.

**You should see** two transistors with the right W and L, and DRC still at zero under both rule
sets:

```
      transistors            2   (1 n, 1 p)
        X0   sky130_fd_pr__nfet_01v8          W=0.65  L=0.15
        X1   sky130_fd_pr__pfet_01v8          W=1  L=0.15

      ports                  VGND VPWR

      DRC, default rule set  0
      DRC, full rule set     0

      LVS                    Netlists do not match.
```

The checker also complains that `X1` is a `pfet_01v8` where it expected a `pfet_01v8_hvt`. Leave
that for now; you'll fix it in Part 8.

## Part 5: Add the contacts

What do the contacts need round them?

The frame's two li stubs, one down from the n-tap and one up from the p-tap, are on the left, so
put the two **source** contacts on the left of the gate, in line with the stubs, and the two
**drain** contacts on the right.

| Shape (layer) | Must be | Rules it must meet |
|---|---|---|
| four diffusion contacts (`licon1.drawing - 66/44`) | 0.17 × 0.17 µm each (`licon.1`), one on each side of the gate in each diffusion | the diffusion past the contact by at least 0.06 µm on both sides along one axis (`licon.5c`), and by at least 0.04 µm all round (`licon.5a`); at least 0.055 µm from the gate (`licon.11`), which on the 0.01 µm grid means 0.06 |
| a poly landing pad (`poly.drawing - 66/20`) | joined to the stripe, in the gap between the two diffusions | poly round the gate contact by at least 0.05 µm on every side (`licon.8`) and 0.08 µm on both sides along one axis (`licon.8a`), so at least 0.27 × 0.33 µm |
| the gate contact (`licon1.drawing - 66/44`) | 0.17 × 0.17 µm, inside the pad | at least 0.19 µm from both diffusions (`licon.14`) |
| the nitride cut (`npc.drawing - 95/20`) | one box over the gate contact | past the gate contact by at least 0.10 µm on every side (`licon.15`). A box the size of the pad does it when the contact sits at least 0.10 µm inside the pad's edges; round a smaller pad, draw the `npc` box larger than the pad |

The gate needs a contact too, but it can't sit on the 0.15 µm stripe. `licon.8` asks for
0.05 µm of poly all round a 0.17 µm cut, and that takes a stripe 0.27 µm wide. That is why the
table has a landing pad of poly in the gap between the diffusions, with the contact on the pad.

Leave room for Part 6 too. The li run that will join the two drain contacts passes the li on the
gate contact, and the two have to stay at least 0.17 µm apart (`li.3`), so keep the drain contacts
well to the right of the gate rather than at the 0.06 µm minimum. The reference cell's are about
0.8 µm from it.

1. Draw the four diffusion contacts on `licon1.drawing - 66/44`, each with the Box tool, a click
   on its lower-left corner, and the typed size 0.17 by 0.17.
2. Draw the pad on `poly.drawing - 66/20`, then the gate contact inside it on
   `licon1.drawing - 66/44`, then the `npc.drawing - 95/20` box. Snapping helps here: a
   corner clicked near the pad's corner lands on it.
3. Run Magic → `Run Magic DRC...` (`drc(full)`, Flat). The message starts
   `No DRC errors in my_inv.` Close the browser.
4. Run Magic → `Check generated layers`. This time the message reads:

   ```
   In my_inv: 5 shapes or cuts that Magic drops (licon1.drawing).
   ```

   Press OK. The browser is small at first and cuts the category names and a finding's lines
   short. Double-click its title bar to maximise it, and drag the right-hand edge of the
   `Cell / Category` column heading to the right until `F3 shape Magic drops` shows whole. Under
   By Category, open `F3 shape Magic drops`, click `licon1.drawing`, and click one of the
   markers. The view zooms to that cut, and the Info pane gives the finding.

   ![The maximised browser with F3 shape Magic drops open. The Info pane gives the finding for one cut: Magic drops it because there is no li at it.](../assets/img/ad104k-l03-05-layers-f3.png){fig-alt="KLayout's Marker Database Browser maximised: By Category open with F3 shape Magic drops and licon1.drawing selected, five markers listed, and the Info pane reading box, then Magic drops this licon1.drawing cut at, its corners, there is no li at it, A licon becomes a contact only where li (67/20) is drawn over it, and the tech-file lines."}

   Why does Magic drop a correctly sized contact cut?

   <details>
   <summary>Answer</summary>

   Magic reads a `licon1` cut as a contact only where li is drawn over it, because a contact
   joins the diffusion or poly below to the li above, and with no li there is nothing for it to
   join. Part 6's li runs cover the cuts, and the five findings go.

   </details>

5. Save (`File → Save`), and run `make`.

**You should see** DRC still 0 under both rule sets, and the layers check reporting the five cuts
as `F3`:

```
      layers check           F1 0, F2 0, F3 5, F4 0
```

`make` fails on them, which is expected here: the FAIL lines further down quote each finding.
The first FAIL line is still the `pfet_01v8` complaint from Part 4.

## Part 6: Wire it in li

Which contacts join which, and how wide does the li have to be?

| Run (`li1.drawing - 67/20`) | Joins |
|---|---|
| VGND | the p-tap's li stub to the NMOS source contact |
| Y | the NMOS drain contact to the PMOS drain contact, on the right of the gate |
| VPWR | the PMOS source contact to the n-tap's li stub |
| A | a patch over the gate contact |

Every run has to cover its contacts with at least 0.08 µm to spare on both sides along one axis
(`li.5`), be at least 0.17 µm wide (`li.1`) and stay at least 0.17 µm from the other runs
(`li.3`). The frame's li stubs are 0.37 µm wide, which leaves 0.10 µm on each side of a contact;
making your runs that wide, and lining the VGND and VPWR runs up with the stubs, is the simplest
way to meet `li.5`. The A patch has to reach li's minimum area too, 0.0561 µm² (`li.6`); a patch
the size of the poly pad does.

1. Draw each run on `li1.drawing - 67/20` with the Box tool and a typed size. Start the VGND run
   on the corner of the p-tap's stub. Zoom in for the VPWR run: its corner sits 0.05 µm from the
   p-diffusion's left edge, close enough for snapping to move it.
2. Run Magic → `Run Magic DRC...` with Style `drc(full)`, Flat. If the message lists rules, open
   each one in the browser, read the rule, fix it, and run DRC again, until the message starts
   `No DRC errors in my_inv.` This is the first DRC that can report `licon.11`, a contact too
   close to the gate, because Magic reads a cut as a contact only once li covers it.
3. Run it once more with Style `drc(fast)`, the default rule set `make` checks first: it says the
   same. The dialog remembers the style you chose last, so set it back to `drc(full)` the next
   time.
4. Run Magic → `Check generated layers`. The five `F3` findings have gone:
   `No generated-layer findings in my_inv.`
5. Save (`File → Save`), and run `make`.

**You should see** DRC 0 under both rule sets, the layers check at `F1 0, F2 0, F3 0, F4 0`, and
LVS reporting `Netlists do not match.` The circuit is there, but `A` and `Y` don't have names
yet (`make` also says `No port called A, Y.`), and Part 8 finds the other difference.

## Part 7: Name the pins

How does netgen know which shape is `A` and which is `Y`?

In GDS a text names a net, and a pin box under the text makes the net a port. You draw both, on
the li layer's label and pin purposes.

1. Click `li1.label - 67/5` in the Layers panel, move the pointer over the drawing and press `T`
   (the Text tool). In the Tool Options panel on the left, the Text tab has a `Text` field: type
   `A` in it and press Return. Move the pointer over the A patch: the text, in a small frame,
   follows the pointer. Click to place it. KLayout draws a text the same small size at every
   zoom, so look closely to find it after the click.

   ![The Text tool, with A in the Text field of Tool Options and the text in its frame under the pointer, over the A patch.](../assets/img/ad104k-l03-06-text.png){fig-alt="The left part of KLayout: the Tool Options panel's Text tab with Text A, Alignment Left and an empty Text size, and beside it the cell's middle with the poly pad's li patch, a small yellow frame holding the letter A at the crosshair on the patch."}

2. Do the same for `Y`, with a click on the Y run.
3. Run Magic → `Check ports`. It checks each text and pin box the way Magic reads them:

   ```
   In my_inv: 2 texts that name nets in Magic but make no ports (A, Y).
   ```

   The browser comes back at its normal size after every check, so maximise it again by
   double-clicking its title bar. Open the `P2` category and click a marker. The finding says
   what to draw:

   ![The browser on the P2 finding for A: the text names a net in Magic but makes no port, and the form both accept is a text on 67/5 over a box on 67/16.](../assets/img/ad104k-l03-07-ports-p2.png){fig-alt="The maximised Marker Database Browser with P2 text names a net in Magic but makes no port selected, two markers, and the Info pane reading text A at its position on 67/5 (li1.label) names a net in Magic but makes no port, so netgen fails pin matching. The form both accept is a text on 67/5 over a box on 67/16."}

   What is the difference between naming a net and making a port?

   <details>
   <summary>Answer</summary>

   A text names the net it sits on, so the extracted netlist calls that net `A`. A port is a
   connection the cell offers to whatever uses it, and only ports appear on the cell's
   `.subckt` line, which is the list netgen matches against the schematic's pins. Magic makes a
   port where a text sits over a pin box on the same layer's pin purpose, so a text alone gives a
   named net that netgen can't match to the schematic's pin `A`.

   </details>

4. Draw a pin box under each text, on `li1.pin - 67/16`, inside the li it names. For A, click
   the lower-left corner of the A patch (snap puts the click on the corner) and type the patch's
   own size. For Y, a box across the width of the Y run, over the `Y` text, does it.
5. Run Magic → `Check ports` again: `No port findings in my_inv.`
6. Save (`File → Save`), and run `make`.

**You should see** four ports, `VGND VPWR A Y`, and two transistors. LVS still says
`Netlists do not match.`; Part 8 finds out why.

## Part 8: Run LVS yourself and fix the PMOS flavour

Why does LVS still fail when DRC is clean and every pin has a name?

1. Run Magic → `LVS with netgen...`. In the dialog, type `spice/my_inv_sch.spice` in Schematic
   and press Tab (or pick the file with Browse...); Subcircuit fills in with `my_inv`. Click OK,
   or press Return. The message reads:

   ```
   my_inv does not match my_inv in my_inv_sch.spice. The report marks nets that differ: 3, device mismatch: 3.
   ```

2. Press OK, maximise the browser, and read its `netgen` category. `device mismatch` has three
   items; click each:

   ```
   layout device sky130_fd_pr__pfet_01v8:1 (no devices) has no schematic partner
   sky130_fd_pr__pfet_01v8: 1 in the layout, 0 in the schematic my_inv
   sky130_fd_pr__pfet_01v8_hvt: 0 in the layout, 1 in the schematic my_inv
   ```

   ![The browser's netgen category, with device mismatch selected and the item for the pfet_01v8 in the Info pane.](../assets/img/ad104k-l03-08-lvs-device-mismatch.png){fig-alt="The maximised Marker Database Browser with netgen open: result, nets that differ and device mismatch, three device mismatch markers, and the Info pane reading sky130_fd_pr__pfet_01v8: 1 in the layout, 0 in the schematic my_inv."}

   Close the browser. Behind it is netgen's own report, open at its end:
   `Final result: Netlists do not match.` Close it too.

   Your layout has a `sky130_fd_pr__pfet_01v8` that the schematic doesn't, and the schematic has
   a `sky130_fd_pr__pfet_01v8_hvt` that your layout doesn't. The flavour of PMOS you get is
   decided by an implant that nothing you've drawn so far mentions, and the foundry's PMOS is
   the high-threshold flavour. Why did DRC never complain?

   <details>
   <summary>Answer</summary>

   Both are legal devices, so DRC has nothing to object to. Only LVS catches the mistake, because
   it compares your devices with the schematic's, and that is the case for always running LVS.

   </details>

3. Draw the high-Vt implant on `hvtp.drawing - 78/44`: one box over the PMOS gate, the place
   where the stripe crosses the p-diffusion, past it by at least 0.18 µm on every side
   (`hvtp.3`). Its lower corner sits close to the p+ implant's edge, so zoom in first.
4. Run Magic → `Check generated layers`. It should say `No generated-layer findings in my_inv.`
   If snapping moved your corner onto the p+ implant's edge, the box stops short of 0.18 µm and
   the check says so:

   ```
   In my_inv: 1 implant or marker that stops short (hvtp).
   ```

   The browser's `F1` item gives the box Magic would draw and ends
   `The rule is hvtp.3 (sky130A.tech:917)`.
   LVS matches with a short `hvtp` as long as it covers the gate, and `make` still fails on the
   `F1`. To fix it, right-click `hvtp.drawing - 78/44` in the Layers panel, choose Show Only
   Selected, select the box, press `Q`, and in Box Properties replace the corner that stops short
   with the same corner of the box the `F1` item gives. Click Ok, and choose Show All again.
5. Run Magic → `LVS with netgen...` again, with the same schematic. The message reads:

   ```
   my_inv matches my_inv in my_inv_sch.spice.
   ```

   ![The LVS message after the hvtp box: my_inv matches my_inv in my_inv_sch.spice, then netgen's Circuits match uniquely.](../assets/img/ad104k-l03-09-lvs-match.png){fig-alt="The Magic: LVS with netgen message box reading my_inv matches my_inv in my_inv_sch.spice, and below it the command line's summary ending netgen: Circuits match uniquely. The layout matches."}

   netgen's report ends `Final result: Circuits match uniquely.`
6. Run Magic → `Run Magic DRC...` with Style `drc(full)`, Flat (`No DRC errors in my_inv.`),
   and `Check generated layers` once more (`No generated-layer findings in my_inv.`).
7. Save (`File → Save`), and run `make`.

**You should see** `PASS`. The two device lines can come out in either order:

```
  WHAT MAGIC FOUND IN gds/my_inv.gds

      transistors            2   (1 n, 1 p)
        X0   sky130_fd_pr__nfet_01v8          W=0.65  L=0.15
        X1   sky130_fd_pr__pfet_01v8_hvt      W=1  L=0.15

      ports                  VGND VPWR A Y

      DRC, default rule set  0
      DRC, full rule set     0

      LVS                    Circuits match uniquely.

      layers check           F1 0, F2 0, F3 0, F4 0

PASS  Two transistors, the right flavours, the right W and L, four ports,
      zero DRC violations under both rule sets, netgen agrees your
      geometry is the schematic, and every implant you drew covers what
      Magic would have drawn.
```

![The finished cell: both transistors with their implants, the five contacts, the four li runs, the pin boxes and the hvtp box over the PMOS gate.](../assets/img/ad104k-l03-10-finished.png){fig-alt="The whole cell in KLayout: the poly stripe crossing a green n-diffusion and a green p-diffusion, their implant outlines, light li runs on the left from each tap to a source contact and on the right joining the two drain contacts, a patch on the gate contact, and a white-crossed hvtp box over the PMOS gate."}

## Part 9: Read what you drew

Where in your geometry do `w=0.65` and `w=1` come from?

1. Extract your cell: Magic → `Extract with Magic...`, Netlist only, OK. The message starts
   `Magic extracted my_inv (netlist only).` A window shows the netlist, and the same netlist is in
   `gds/my_inv.magic.spice` beside your layout. Find `w=0.65` on the NMOS line and `w=1` on the
   PMOS line, both at `l=0.15`.
   [Extraction](../guide/extraction-is-reverse-engineering.md#reading-the-netlist) explains every
   field. Your `ad=` and `pd=` (the drain's area and perimeter) depend on where you put the
   contacts and the gate, so they won't match anyone else's unless your diffusions and contacts
   sit where the reference's do. The reference cell, `solutions/inv_ref.gds`, extracts as:

   ```spice
   .subckt inv_ref A Y VPWR VGND
   X0 Y A VGND VGND sky130_fd_pr__nfet_01v8 ad=0.715 pd=3.5 as=0.6175 ps=3.2 w=0.65 l=0.15
   X1 Y A VPWR VPWR sky130_fd_pr__pfet_01v8_hvt ad=1.1 pd=4.2 as=0.95 ps=3.9 w=1 l=0.15
   .ends
   ```

   So the reference cell's NMOS drain area is 0.715 µm² and its PMOS drain area is 1.1 µm².
   [Lab 05](../labs/lab-05-what-it-costs-overview.md) compares those two numbers with the
   foundry cell's.

2. Find the 0.65 µm in the layout. Zoom in on the NMOS, press `K` for the ruler, and measure
   along the stripe from the n-diffusion's bottom edge to its top edge, where the stripe crosses
   it. The ruler's label reads `H=0.65`: the stripe's width is L, and the diffusion's height under
   it is W.
   Shift+K clears the ruler.

**You should see** `w=0.65` and `w=1`, both at `l=0.15`, and you should be able to point at the
box whose height is `w=0.65`.

## Finishing

You're done when `make` ends in `PASS` on your own `gds/my_inv.gds`, and the
`gds/my_inv.magic.spice` you extracted shows two devices, `w=0.65` and `w=1`, both at `l=0.15`.

Questions:

- Which box's height is `w=0.65`? Part 9, step 2 answers it.
- Why did your cell need LVS, as well as DRC, to show that it was the wrong circuit? Part 8
  answers it.

Submit: nothing for this lab.

## Going further (optional)

After yours passes, compare it with the reference:

- `make refcheck` runs every check on the reference cell instead of yours.
- `src/build_inv_ref.py` draws the reference cell shape by shape, in this lab's order, with a
  comment on every shape saying which rule its numbers come from. `make ref` runs it. The
  package's [`solutions/README.md`](https://github.com/uoftasic/ad104-k/tree/main/labs/lab-03-draw-an-inverter/solutions)
  says why the reference is drawn the way it is.

Next on the Course path: read [Instances and hierarchy](../guide/cells-are-lego.md), then do
[Lab 04: A buffer and an AND gate](../labs/lab-04-buffer-and-and-overview.md).
