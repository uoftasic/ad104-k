# Lab 02: Break it on purpose

In this lab you'll fix five copies of the same inverter. We put one mistake in each copy, and each
mistake breaks a real SKY130 design rule (three of them break two rules at once, as Part 1
shows). You'll do the work in KLayout, the way a layout engineer does: find each violation with
the `Magic` menu's DRC, read its rule in the Marker Database Browser, measure the shapes, and
change them until DRC is clean, then extract the last cell and run LVS on it yourself. We've put
this lab before you draw anything of your own on purpose, because the best time to read your
first DRC errors is on a layout you have no attachment to.

Package: [`labs/lab-02-break-it-on-purpose/`](https://github.com/uoftasic/ad104-k/tree/main/labs/lab-02-break-it-on-purpose)

## Before you start

- Finish [Lab 01](../labs/lab-01-open-the-cell-overview.md), so the course is loaded, your tools
  check out, and you know the `Magic` menu, `Show Only Selected` and `Q` from its Parts 3 to 7.
- Read [Drawing in KLayout](../guide/drawing-in-klayout.md),
  [Reading DRC errors](../guide/drc-is-a-conversation.md) and
  [The full DRC rule set](../guide/the-rule-set-you-are-not-running.md).
- Keep the [DRC error decoder](../reference/drc-error-decoder.md) open in another tab.

**Time:** about 2.5 hours, an estimate. Each `make` takes about 4 seconds (we timed clean runs
at 3.7 s, 3.8 s and 3.9 s).

## Part 1: Run the checker on all five cells

What does each cell break, as the checker sees it?

1. Go into the lab package and run it:

   ```bash
   cd labs/lab-02-break-it-on-purpose
   make
   ```

   As shipped, it prints:

   ```
     FIVE CELLS, FIVE MISTAKES

     cell      DRC default  DRC full   LVS
     -------------------------------   ------------------------
        drc_01           4         4   match
        drc_02           2         2   match
        drc_03          14        14   match
        drc_04           2         2   match
        drc_05           0         1   Netlists do not match

     drc_01 still breaks:
         N-well overlap of P-Diffusion < 0.18um (diff/tap.8)
         N-well width < 0.84um (nwell.1)
     drc_02 still breaks:
         Local interconnect overlap of poly contact < 0.08um in one direction (li.5)
     drc_03 still breaks:
         poly overlap of poly contact < 0.08um in one direction (licon.8a)
         poly overlap of poly contact < 0.05um (licon.8)
     drc_04 still breaks:
         Local interconnect spacing < 0.17um (li.3)
     drc_05 still breaks:
         All nwells must contain metal-connected N+ taps (nwell.4)
         P-diff distance to N-tap must be < 15.0um (LU.3)

   FAIL  Still to fix: drc_01, drc_02, drc_03, drc_04, drc_05

         Open a cell in KLayout (`klayout -e -n sky130A gds/drc_01.gds &`),
         run Magic > Run Magic DRC... with Style drc(full) and Mode Flat, and
         read the rule in the Marker Database Browser. Save with File > Save
         before you run make again.
   ```

2. Before you touch anything, look at the `drc_03` row. It reports 14 violations, even though we
   changed only one number in that cell. How can one mistake produce fourteen?

   <details>
   <summary>Answer</summary>

   A single contact that is 0.01 µm short of its enclosure produces fourteen error tiles, because
   Magic reports each edge of the offending region separately. So the violation count tells you
   how many tiles Magic flagged rather than how many mistakes there are, and fourteen errors can
   mean a single number to change.

   </details>

3. Now look at the `drc_05` row. It has zero violations under the default rule set, yet netgen
   says the netlists do not match, so the cell passes the default check and is still the wrong
   circuit. You'll come back to it in Part 5.

**You should see** `FAIL` and all five cells listed under "Still to fix".

## Part 2: Read one violation in KLayout

How do you get the tools to show you a violation and name its rule? Work through `drc_02` once
with these steps; Parts 4 and 5 repeat them for the other cells.

1. Open the cell in KLayout, from the package folder:

   ```bash
   klayout -e -n sky130A gds/drc_02.gds &
   ```

   Wait until `drc_02.gds` shows in the title bar, and maximise the window.

2. Choose `Magic → Run Magic DRC...`, set `Style` to `drc(full)`, `Mode` to `Flat` and `Area` to
   `Whole cell`, and click `OK`. The message starts
   `Magic counts 2 DRC errors in drc_02. The report has 2 error markers, rule li.5.` Magic's
   count, 2, is the number in `make`'s table.

3. Click `OK`. The Marker Database Browser opens below the menu bar, over the drawing. Drag it
   to the left by its title bar, and open `By Category`, `Magic DRC` and `li.5`. Click the
   message under `li.5`, then the first marker in the `Markers` list. The drawing zooms to the
   error, and `Info` gives Magic's message,
   `Local interconnect overlap of poly contact < 0.08um in one direction (li.5)`, and the rule
   sets that have the rule, `drc(fast), drc(full), drc(routing)`. The rule has a second marker
   below the first in the list; click it too.

   ![The browser with li.5 open and its first marker selected; the drawing has zoomed to the poly contact.](../assets/img/ad104k-l02-01-marker-li5.png){fig-alt="KLayout with the Marker Database Browser on the left. Directory: By Category open, Export in green, Magic DRC 2 (1) open, li.5 2 (1) open with its message selected. Markers: two markers, the first selected, 1 / 2. Info: Local interconnect overlap of poly contact less than 0.08um in one direction (li.5) [drc_02], then Magic's message and In the styles: drc(fast), drc(full), drc(routing). To the right, the drawing is zoomed on the gate's poly pad, with the li square and the contact on it and a small yellow marker box at the contact's lower-left corner."}

4. Look up `li.5` in the [DRC error decoder](../reference/drc-error-decoder.md). Its name ends
   in "in one direction", and so does `licon.8a` on `drc_03`. As
   [Reading DRC errors](../guide/drc-is-a-conversation.md#in-one-direction) explains with
   examples, it means that you pick an axis, x or y, and on that axis the outer layer must extend
   past the inner one by at least the rule's amount **on both sides**. Only one axis needs to be
   generous, which is why the fix often costs you nothing.

The `Efabless sky130` menu, after `Help`, holds KLayout's own DRC decks. Its `Run DRC (Full)`
finds two of this lab's five mistakes, `li.5` on `drc_02` and `li.3` on `drc_04`, when we ran
it on the cells as shipped. The course uses the `Magic` menu because it runs the rules `make`
grades with.

**You should see** `li.5` named in the browser, and Magic counting 2 errors.

## Part 3: Measure and fix drc_02

How far does the li reach past the contact, and how far does the rule say it has to?

1. Click `Close` in the browser. Show only `li1.drawing` (right-click it in the `Layers` panel,
   `Show Only Selected`), click the li square over the poly contact, and press `Q`. Its corners
   read (1.34, 2.44) and (1.60, 2.75). Close the window, show only `licon1.drawing`, and do the
   same on the contact under it: (1.34, 2.44) and (1.51, 2.61), 0.17 µm square.

2. Work out how far the li reaches past the contact on each side, and compare it with what
   `li.5` asks for. Decide which edge to move, and how far, and check in the decoder that the
   bigger li stays clear of the `Y` wire to its right (`li.3`).

   <details>
   <summary>Hint: the margins</summary>

   The li is flush with the contact on the left and at the bottom, and reaches 0.09 µm past it on
   the right and 0.14 µm at the top. `li.5` wants 0.08 µm on both sides of one axis. Moving the
   left edge out by 0.08 µm or more satisfies it in x; moving the bottom edge down by 0.08 µm or
   more satisfies it in y.

   </details>

3. Make the change in the li's properties. Show only `li1.drawing` again, click the li square,
   press `Q`, type the new coordinate over the old one in `Lower left (x/y)`, press Tab, and
   click `Ok`. To undo a change, press `U` with the pointer over the drawing.

   ![Object Properties of the li square, with its lower-left x changed to 1.26000.](../assets/img/ad104k-l02-02-properties-edit.png){fig-alt="The Object Properties window for 67/20 - Box(1.26,2.44;1.6,2.75) on li1.drawing - 67/20 - 67/20 in cell drc_02. Corners: lower left x 1.26000, y 2.44000 (highlighted), upper right x 1.60000, y 2.75000; width and height 0.34000 and 0.31000. Ok and Cancel buttons."}

4. Show all the layers again and re-check with `Magic → Run Magic DRC...` (`drc(full)`, `Flat`).
   The menu's checks read the layout as it is in KLayout, so you don't need to save first. The
   message reads `No DRC errors in drc_02.` If it doesn't, read the rule again in the browser.

5. Save with `File → Save`. KLayout writes the file at once, with no dialog, and the `[+]`
   that marked unsaved changes goes from the title bar. Don't press Ctrl+S: in the workbench it
   belongs to `Save Hierarchical Layout`, as the `File` menu shows. `make` reads the file, so
   save before every `make`.

   ![KLayout's File menu, with Save in its lower half and Ctrl+S next to Save Hierarchical Layout.](../assets/img/ad104k-l02-03-file-save.png){fig-alt="KLayout's File menu, open. Near the top: New Layout, New Panel, New Hierarchical Layout... Ctrl+N, Open Hierarchical Layout... Ctrl+O, Save Hierarchical Layout Ctrl+S, Save Hierarchical Layout As... Ctrl+Shift+S. Further down: Open, Open In Same Panel, Open In New Panel, Close, Close All, Clone Panel, Reload, Open Recent, Import, then Save, Save As, Save All and Writer Options, then Setup, Screenshot and Layout Properties."}

6. In the terminal, run the checker:

   ```bash
   make
   ```

**You should see** `drc_02` at `0` in both DRC columns and `match` in LVS.

## Part 4: Fix drc_04, drc_01 and drc_03

What does each rule protect, and what change satisfies it? Work on one cell at a time, starting
with `drc_04`.

1. Close KLayout (`File → Exit`) and start it on the next cell:

   ```bash
   klayout -e -n sky130A gds/drc_04.gds &
   ```

   Start KLayout from the terminal for each cell rather than with `File → Open`. Started this
   way, KLayout opened a second file without the SKY130 technology in our tests, with bare
   layer numbers in place of names, and it replaced the cell you had open. Open one cell per
   KLayout, too: with more than one layout loaded, the `Box` tool you'll use in Part 6 crashed
   KLayout in our tests.

2. Find the violation with the Part 2 steps: `Magic → Run Magic DRC...` (`drc(full)`, `Flat`),
   then the rule and its markers in the browser. Look the rule up in the
   [DRC error decoder](../reference/drc-error-decoder.md) and work out what it protects.

3. Measure the shapes the rule names: click each one and press `Q`, with `Show Only Selected`
   on its layer so that the click picks the shape you mean. Decide what to change. Work from
   what the rule asks for with a comfortable margin, rather than nudging shapes until the
   markers go away.

4. Change the shape's corners in its properties, as in Part 3. Re-check with
   `Run Magic DRC...` until the message says there are no errors, then save with `File → Save`.

5. Repeat steps 1 to 4 for `drc_01` and `drc_03`, then run `make` in the package folder.

   ![The browser on drc_03: Magic DRC with licon.8a 8 (8) and licon.8 10 (10).](../assets/img/ad104k-l02-04-drc03-rules.png){fig-alt="The Marker Database Browser for drc_03.gds. Directory: By Cell 19 (18), By Category open with Export in green (1 - all waived) and Magic DRC 18 (18) open, listing licon.8a 8 (8) and licon.8 10 (10). The Markers and Info panes are empty."}

   On `drc_03` Magic counts 14 errors and the report has 18 markers: Magic marks some of its
   error tiles with more than one box.

If you get stuck, open the hint for that cell only, and only after you have tried.

<details>
<summary>Hint for drc_04</summary>

`li.3` is a spacing rule, so this violation means that two wires on different nets are too close
together. The `A` pad's li reaches toward the `Y` wire on its right: pull its right edge back,
and keep enough li round the contact for `li.5`.

</details>

<details>
<summary>Hint for drc_01</summary>

`diff/tap.8` is an enclosure rule. An implant mask has to extend past what it is implanting,
because two masks never align perfectly. Here the n-well has to reach further below the
p-diffusion: select the `nwell.drawing` box and move its lower edge down. Then check
`diff/tap.9` in the decoder, so the well doesn't come too close to the n-diffusion below. The
same change clears `nwell.1`.

</details>

<details>
<summary>Hint for drc_03</summary>

The poly pad round the gate's contact is a box of its own on `poly.drawing`, 0.25 µm square,
with 0.04 µm of poly round the 0.17 µm cut on every side. `licon.8` wants 0.05 all round and
`licon.8a` wants 0.08 on both sides of one axis, so the pad has to be at least 0.27 µm square and
at least 0.33 µm on one axis, centred on the cut. Check `licon.14` and `poly.4` too, so the
bigger pad stays clear of the diffusions above and below it.

</details>

[`solutions/README.md`](https://github.com/uoftasic/ad104-k/tree/main/labs/lab-02-break-it-on-purpose/solutions)
in the package explains how to get unstuck without reading the answer.

**You should see** `drc_01` to `drc_04` at `0` in both DRC columns, still `match` in LVS.

## Part 5: drc_05 under the full rule set and LVS

The default checker has reported `drc_05` clean since your first run, yet the cell is wrong.
Which tools notice, and what are they telling you?

1. Start KLayout on `gds/drc_05.gds`. Choose `Magic → Run Magic DRC...`, open the `Style` list
   and pick `drc(fast)`, the default rule set; `Mode` stays `Flat`. Click `OK`. The message
   reads `No DRC errors in drc_05.`

   ![The Run Magic DRC window with the Style list open: drc(fast), drc(full), drc(routing).](../assets/img/ad104k-l02-05-style-list.png){fig-alt="The Run Magic DRC (sky130A) window with its Style list dropped down, showing drc(fast), drc(full) highlighted, and drc(routing). Under the list, Mode with Flat: Magic's verdict on the flattened mask selected, Area Whole cell, the note on modes, and OK and Cancel."}

2. Run it again with `Style` set to `drc(full)`. The message reads
   `Magic counts 1 DRC error in drc_05. The report has 3 error markers, 2 rules: LU.3 2, nwell.4 1.`,
   and the browser names `P-diff distance to N-tap must be < 15.0um (LU.3)` and
   `All nwells must contain metal-connected N+ taps (nwell.4)`. Both are context rules, which a
   cell can satisfy only with help from what is placed around it
   ([Anatomy of a standard cell](../guide/anatomy-of-a-standard-cell.md#why-the-cell-has-no-well-tap)
   explains why).

3. Extract the cell: `Magic → Extract with Magic...`, `Netlist only`, `OK`. Click `OK` in the
   message and `Close` in the browser, and read the PMOS line in the netlist window:

   ```spice
   X1 Y A VPWR w_0_600# sky130_fd_pr__pfet_01v8_hvt ad=1.1 pd=4.2 as=0.95 ps=3.9 w=1 l=0.15
   ```

   ![The netlist window for drc_05: the PMOS line has w_0_600# as its fourth terminal.](../assets/img/ad104k-l02-06-netlist.png){fig-alt="Magic's netlist of drc_05: the NGSPICE header, .subckt drc_05 A Y VPWR VGND, X0 Y A VGND VGND sky130_fd_pr__nfet_01v8 ... w=0.65 l=0.15, X1 Y A VPWR w_0_600# sky130_fd_pr__pfet_01v8_hvt ad=1.1 pd=4.2 as=0.95 ps=3.9 w=1 l=0.15, and .ends. A Close button at the bottom right."}

   Close the netlist window.

4. Run LVS on the cell: `Magic → LVS with netgen...`, `Browse...`, the `spice` folder,
   `inv_sch.spice`. The inverter in that file is called `my_inv`, and the `Subcircuit` list
   picks it, so a cell called `drc_05` can be compared with it. Click `OK`. The message reads
   `drc_05 does not match my_inv in inv_sch.spice. The report marks nets that differ: 1, net only in the layout: 1.`,
   with netgen's verdict under it: `Netlists do not match.`

5. Click `OK`. In the browser, open `By Category` and `netgen`, and click
   `net only in the layout`, then its marker. `Info` names the net,
   `w_0_600#, Magic type nw at (0.000, 3.000)`, says it is the fourth pin of the
   `pfet_01v8_hvt`, and that netgen found no schematic net to pair it with.

   ![The browser after LVS: netgen with result, nets that differ and net only in the layout.](../assets/img/ad104k-l02-07-lvs-browser.png){fig-alt="The Marker Database Browser for drc_05.gds after LVS. Directory: By Category open, Export in green, netgen 4 (3) open with result 2 (2), nets that differ 1 (1) and net only in the layout 1, which is selected. Info: net only in the layout [drc_05], Nets of Magic's netlist that netgen could not pair with a schematic net, marked at the point Magic's .ext file gives for them."}

6. `Close` the browser. Behind it, netgen's report shows the same thing from netgen's side: the
   layout has 5 nets where the schematic has 4, and `w_0_600#` has `(no matching net)`.

   ![netgen's report for drc_05: 5 nets against 4, and w_0_600# with no matching net.](../assets/img/ad104k-l02-08-netgen-report.png){fig-alt="netgen's report window. Subcircuit summary: both circuits have one nfet and one pfet_01v8_hvt and 2 devices; Number of nets: 5 Mismatch for drc_05 and 4 Mismatch for my_inv. NET mismatches: Net VPWR on both sides, with the pfet's pins 1 and 3 on the layout side and also pin 4 on the schematic side; Net w_0_600# with the pfet's pin 4 on the layout side and (no matching net) on the schematic side. Netlists do not match. The subcircuit pins VPWR, VGND, A and Y listed for both. Final result: Netlists do not match."}

   The two circuits have the same two devices, and netgen reports the mismatch without ever using
   the word "tap". What is `w_0_600#`, and why is the PMOS body on it?

   <details>
   <summary>Answer</summary>

   `w_0_600#` is the PMOS body. It's an invented node name, and the body is on it instead of on
   VPWR because the n-well tap has no contact on it, so nothing ties the well to VPWR.

   </details>

   Close the report window.

**You should see** no errors under `drc(fast)`, `LU.3` and `nwell.4` under `drc(full)`,
`Netlists do not match.` from netgen, and the PMOS body on `w_0_600#`.

## Part 6: Fix drc_05

What does the cell need, and how do you draw a contact exactly 0.17 µm square?

1. Work out what is missing and where it goes, from the rule names and the PMOS line. Every cut
   in SKY130 is exactly 0.17 × 0.17 µm (`licon.1` in the decoder), and it has to sit inside the
   shapes it joins with the margins the decoder gives.

   <details>
   <summary>Hint: what to draw</summary>

   The n-well tap, the `tap.drawing` strip near the top of the n-well, needs a contact under the
   li wire that runs down from the VPWR rail. Draw it on `licon1.drawing`, where the li and the
   tap overlap; `licon.7` sets how far the tap has to extend past it. Magic reads a `licon1` cut
   over a tap, with li over it, as the tap's contact.

   </details>

2. Draw the contact with the `Box` tool and a typed size:
   1. Zoom in on where the contact goes, with the mouse wheel over that spot.
   2. Click `licon1.drawing` in the `Layers` panel. New shapes go on the layer selected there.
   3. Press `R` with the pointer over the drawing (or click `Box` in the toolbar), and click
      where the contact's lower-left corner goes. Clicks snap to a 0.01 µm grid, and to the
      corners of shapes near the pointer.
   4. Press Tab: the `w:` field at the top left of the drawing takes the keyboard. Type `0.17`,
      press Tab, type `0.17` in `h:`, and press Return. KLayout draws the box at that size from
      the corner you clicked.
   5. Press Escape and click `Select` in the toolbar to leave the `Box` tool.

   ![The Box tool with w: 0.17 and h: 0.17 typed, before Return, over the n-tap.](../assets/img/ad104k-l02-09-box-typed.png){fig-alt="The top-left part of KLayout's drawing, zoomed in on drc_05's n-tap. Two fields at the top left read w: 0.17 and h: 0.17. The crosshair cursor sits on the tap, inside the vertical li wire, where the box's corner was clicked."}

3. Choose `Magic → Run Magic DRC...` with `Style` set to `drc(full)`. The message reads
   `No DRC errors in drc_05.`

4. Run `Magic → LVS with netgen...` again; the window keeps `inv_sch.spice` and `my_inv`.
   Click `OK`. The message reads `drc_05 matches my_inv in inv_sch.spice.`, with
   `netgen: Circuits match uniquely. The layout matches.` under it. Close the message, the
   browser and the report.

5. Save with `File → Save`, and run `make` in the terminal.

6. If you had only run the default rule set, what would have told you about this cell?

   <details>
   <summary>Answer</summary>

   Netgen would have. LVS reported `Netlists do not match` on a cell that the default rule set
   called clean.

   </details>

The habit to take from this part is the rule of thumb from
[The full DRC rule set](../guide/the-rule-set-you-are-not-running.md#the-rule-of-thumb):
**before you believe a clean `drc(fast)`, run `drc(full)`.** The labs' checkers show you both
counts, but tools outside this course won't do that for you.

**You should see** `drc_05` at `0` under both rule sets and `match` in LVS, and `make` ending in
`PASS`.

## Part 7: Erase instead of fix

What happens if you make a violation go away by deleting the shape that broke the rule? You
could take every one of these cells to zero violations that way, so try it once, on `drc_04`.

1. Start KLayout on `gds/drc_04.gds`, which you fixed in Part 4. With the `Select` tool, drag a
   box round the `A` pad, the li square on the gate's poly pad, from just below and left of the
   li to just above and right of it. KLayout selects the shapes that lie entirely inside the box:
   the li, the pin box and text that make it the `A` port, the contact and its `npc`. The poly
   pad sticks out of the box, so it stays unselected. The status bar said
   `selected: 5 objects` when we did it. Press Del.

   ![The A pad's shapes selected by a drag, outlined in yellow on the gate's poly pad.](../assets/img/ad104k-l02-10-erase-select.png){fig-alt="Part of drc_04 in KLayout: the vertical poly stripe with its square pad, and on the pad the A pad's li square, contact, pin box and text outlined in yellow as selected. The poly pad's red outline and the Y wire to the right are not highlighted."}

2. Choose `Magic → Run Magic DRC...` (`drc(full)`); the message reads `No DRC errors in drc_04.`
   Save with `File → Save`, and before you run `make`, predict what it will show in the DRC and
   LVS columns for `drc_04`.

3. Run `make`. The cell is clean under both rule sets, the LVS column says
   `Top level cell failed pin matching`, and `make` adds:

   ```
     Note: drc_04 is clean and no longer an inverter.
     Erasing the shape that broke the rule is not a fix. Move it, resize it,
     or add the thing it needed - the circuit has to survive.
   ```

   Why does this lab run LVS on all five cells, and not only on `drc_05`?

   <details>
   <summary>Answer</summary>

   Because a change that satisfies DRC can break the circuit, as erasing the pad just did. A
   layout has two jobs, passing the rules and being the right circuit, and a change that does one
   at the expense of the other hasn't moved you forward.

   </details>

4. Put the pad back: press `U` with the pointer over the drawing to undo the delete. Save again,
   and run `make` again.

**You should see** the note in step 3, and then `drc_04` back to `match` and `make` ending in
`PASS`.

## Finishing

You're done when `make` ends in `PASS`, with all five of your fixed cells at 0 violations under
both rule sets and `match` in LVS.

Questions:

- What does "in one direction" mean in a rule name? Part 2, step 4 explains it.
- Which cell would you have shipped broken if you had only run the default rule set, and what
  would have warned you? Part 6, step 6 answers it.

Submit: nothing for this lab.

## Going further (optional)

To start again or check your answers:

```bash
make reset        # throw your fixes away and rebuild the five broken cells
make solutions    # write the answer key into solutions/
```

`tcl/make_broken.tcl` generates the broken cells and has one `BREAK` comment for each change, so
it doubles as the answer key. Read it after you finish, not before.

Next on the Course path: read [Stick diagrams](../guide/stick-diagrams.md),
[Extraction](../guide/extraction-is-reverse-engineering.md) and
[Layout versus schematic (LVS)](../guide/lvs-asks-a-different-question.md), then do
[Lab 03: Draw an inverter](../labs/lab-03-draw-an-inverter-overview.md).
