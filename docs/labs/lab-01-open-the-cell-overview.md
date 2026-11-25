# Lab 01: Open a cell you did not draw

You'll load this course into the workbench, open the foundry's own inverter,
`sky130_fd_sc_hd__inv_1`, in KLayout, and measure it and its two transistors yourself. Then
you'll check the cell from KLayout's `Magic` menu: DRC under two rule sets, extraction, and LVS
with netgen. `make` runs the same checks at the end, and when its numbers match yours you know
your toolchain works, so any problem you run into after this lab is a problem in your drawing.

Package: [`labs/lab-01-open-the-cell/`](https://github.com/uoftasic/ad104-k/tree/main/labs/lab-01-open-the-cell)

## Before you start

- Read [Getting started](../guide/getting-started.md),
  [What a layout is](../guide/what-a-layout-actually-is.md), [SiliWiz](../guide/siliwiz.md) and
  [Anatomy of a standard cell](../guide/anatomy-of-a-standard-cell.md).
- Finish [IC101](https://uoftasic.com/ic101/): you need the `workspace` clone and the noVNC
  desktop.
- Keep the [KLayout cheat sheet](../reference/klayout-cheatsheet.md) open in another tab.
- Have paper or a text file ready for the numbers you measure in Parts 3 and 4.

The steps write KLayout's menus as `Menu → Item`: click the menu's name in the menu bar along the
top of the window, then the item.

**Time:** about 1.5 hours (an estimate), plus 20 minutes for the optional SiliWiz part. `make`
itself takes about 5 seconds.

## Part 1: Load the course

If you haven't set up the workbench yet, do
[IC101 Lab 03](https://uoftasic.com/ic101/labs/lab-03-launch-the-workbench-overview.html) first.

1. Start the noVNC desktop the way IC101 showed you, and open a terminal on it. Type every
   command in this lab in that terminal, not on your laptop.

2. Check the PDK. A new terminal on the desktop has already loaded the course environment, and
   running the first line again does no harm.

   ```bash
   . /foss/designs/common/.designinit
   echo $PDK
   ```

   `echo $PDK` must print `sky130A`. If it prints `ihp-sg13g2`, which is the image's default,
   the first line didn't run in this terminal.

3. Get the course files with `mod`, a command that `.designinit` defines.

   ```bash
   mod add ad104-k     # first time only
   mod ad104-k         # puts you in the course folder
   ```

4. Check the versions of the four tools whose output this course prints:

   ```bash
   klayout -v
   magic --version
   netgen -batch quit | grep '^Netgen'
   ngspice --version | grep ngspice-
   ```

   ```
   KLayout 0.30.11
   8.3.681
   Netgen 1.5.323 compiled on Tue Aug 25 11:33:45 AM CEST 2026
   ** ngspice-47 : Circuit level simulation program
   ```

   If you have a different version, your outputs may not match the ones printed in these labs.
   You draw in KLayout. Magic and netgen check what you draw: KLayout's `Magic` menu runs them
   for you, and so does `make`.

| What you see | What it means |
|---|---|
| `.designinit: No such file or directory` | The workspace isn't set up, so do IC101 Lab 03. This course needs it: the workspace installs the KLayout plugin that adds the `Magic` menu. |
| KLayout has no `Magic` menu between `Macros` and `Help` | `.designinit` didn't run in the terminal you started KLayout from. Close KLayout, run `. /foss/designs/common/.designinit` in that terminal, and start KLayout again. If the menu is still missing, `KMP_MENU=0` is set, which turns it off: run `unset KMP_MENU` and start KLayout again. |
| `couldn't read Username for 'https://github.com'` on `mod add ad104-k` | The repo didn't answer an anonymous request. That's a problem on our side rather than anything you did, so please tell us in [Discord](https://discord.gg/hrJnP5UsGz). |

For anything else, see IC101's [Troubleshooting](https://uoftasic.com/ic101/reference/troubleshooting.html)
page.

**You should see** `sky130A` from step 2 and the four versions from step 4.

## Part 2: Open the cell in KLayout

What does KLayout show you, and how do you move round it?

1. From the course folder, go into the lab package and start KLayout on the foundry's cell:

   ```bash
   cd labs/lab-01-open-the-cell
   klayout -e -n sky130A gds/sky130_fd_sc_hd__inv_1.gds &
   ```

   `-e` opens KLayout as an editor, with its drawing tools; you won't change anything in this
   lab. `-n sky130A` applies the SKY130 technology, which gives the layers their names and
   colours. The `&` gives you the terminal back while KLayout stays open. The file is the
   foundry's cell as Magic writes it from the PDK; the package ships it.

2. Wait until the file name shows in the window's title bar:
   `KLayout 0.30.11 - sky130_fd_sc_hd__inv_1.gds [sky130_fd_sc_hd__inv_1]`. That took 5 to 10
   seconds in our runs. The first time, a `Tip` window asks about showing the full hierarchy;
   click `Yes`. Then maximise the window by double-clicking its title bar.

   ![KLayout maximised with the inverter: the menu bar, the toolbar, Cells and Tool Options on the left, the drawing in the middle and the Layers panel on the right.](../assets/img/ad104k-l01-01-open.png){fig-alt="KLayout filling the screen. The menu bar reads File, Edit, View, Bookmarks, Display, Tools, Macros, Magic, Help, Efabless sky130. Under it a toolbar with Back, Forward, Select, Move, Ruler+, Add, Polygon, Box, Text, Path, Instance, Partial, Align, Move Quickly, Pin and a sky130A button. On the left the Cells panel shows sky130_fd_sc_hd__inv_1, with Libraries and Tool Options below it. The inverter's layout fills the middle, and a narrow Layers panel on the right lists layer names cut short. The status bar at the bottom shows sky130A at the left and xy coordinates at the right."}

3. Find the parts of the window. Along the top are the menus, `File` to `Efabless sky130`, and a
   toolbar with the editing tools. On the left, the `Cells` panel lists the cells in the file;
   this one has the single cell `sky130_fd_sc_hd__inv_1`. On the right is the `Layers` panel.
   At the bottom, the status bar shows the technology, `sky130A`, at the left, and the pointer's
   position in µm after `xy` at the right. The `Magic` menu comes from the klayout-magic-pcells
   plugin, which the workspace installs: it runs Magic and netgen on the layout KLayout shows.

4. The `Layers` panel cuts the names short. Drag its left edge to the left until they fit. Each
   row gives a layer's name, then its GDS layer and datatype: `poly.drawing - 66/20 - 66/20` is
   poly, layer 66, datatype 20. The panel lists only the layers that have shapes in this cell.

   ![The Layers panel widened: pwell.pin to boundary, each with its GDS numbers.](../assets/img/ad104k-l01-02-layers.png){fig-alt="KLayout's Layers panel, widened so that each row shows a colour swatch and a full name: pwell.pin - 122/16, pwell.label - 64/59, nwell.drawing - 64/20, nwell.pin - 64/16, nwell.label - 64/5, diff.drawing - 65/20, psdm.drawing - 94/20, nsdm.drawing - 93/44, poly.drawing - 66/20, hvtp.drawing - 78/44, licon1.drawing - 66/44, npc.drawing - 95/20, li1.drawing - 67/20, li1.pin - 67/16, li1.label - 67/5, mcon.drawing - 67/44, met1.drawing - 68/20, met1.pin - 68/16, met1.label - 68/5, areaid.standardc - 81/4, text.drawing - 83/44 and boundary - 236/0."}

5. Move round the cell. Keep the pointer over the drawing while you press keys. Press `F` to fit
   the whole cell in the window (`Display → Zoom Fit`), and `Z` and `Shift+Z` to zoom in and
   out. The mouse wheel over the drawing zooms in and out round the pointer.

**You should see** the whole cell after `F`, with `sky130_fd_sc_hd__inv_1` in the title bar.

## Part 3: Find the parts

What is in the foundry's inverter, and what is missing from it?

1. Using [Anatomy of a standard cell](../guide/anatomy-of-a-standard-cell.md) as a map, find
   these on screen. The figure in
   [What a layout is](../guide/what-a-layout-actually-is.md#the-layers-bottom-to-top) shows which
   layer is which.

   - the n-well across the top, and the p-diffusion inside it
   - the n-diffusion in the bottom half
   - the one poly stripe that crosses both diffusions, which is why the two gates are connected
     without a wire
   - the two metal1 rails, one along the bottom and one along the top
   - the contacts, the small squares on `licon1.drawing` and `mcon.drawing`

2. Look at one layer on its own. Right-click `poly.drawing` in the `Layers` panel and choose
   `Show Only Selected`: the drawing keeps only the poly stripe. Right-click again and choose
   `Show All` to bring the other layers back. You'll use this a lot, because shapes on many
   layers sit on top of each other.

   ![The right-click menu of the Layers panel, with Show Only Selected and Show All.](../assets/img/ad104k-l01-03-layer-menu.png){fig-alt="The Layers panel with the poly.drawing row highlighted, and a menu opened beside it listing Select All, Invert Selection, Tabs, Visibility Follows Selection, Hide, Hide All, Show, Show All, Show Only Selected, Toggle Visibility, Make Valid, Make Invalid, Rename, Hide Empty Layers (ticked), Test For Shapes In View, Select Source, Sort By, Delete Layer Entry, Insert Layer Entry, Add Other Layer Entries, Clean Up Layer Entries, Group, Ungroup, Regroup Layer Entries, Copy, Cut and Paste."}

   Rest the pointer on a shape for a moment and the status bar names it, for example
   `polygon(#points=8) on poly.drawing - 66/20 - 66/20 in sky130_fd_sc_hd__inv_1@1`.

3. Measure from rail to rail with the ruler. Press `K` (or click `Ruler+` in the toolbar), click
   on the bottom rail halfway up it, then on the top rail halfway up it. The rails are drawn
   as paths 0.48 µm wide along their centre lines, and the ruler snaps to those lines. The
   status bar reads `lx: 0.00000  ly: 2.72000  l: 2.72000`: the rails run along the cell's
   bottom and top edges, y = 0 and y = 2.72 µm, each straddling its edge. If you get another
   number, a click snapped to a rail's edge; press `Shift+K` to clear the ruler and try again
   nearer the middle. Press `Escape` to leave the ruler, and `Shift+K` to clear the rulers you
   drew.

   ![The ruler from the bottom rail to the top one, and the status bar reading l: 2.72000.](../assets/img/ad104k-l01-04-ruler-rails.png){fig-alt="KLayout with the whole inverter and a thin vertical ruler from the bottom metal1 rail to the top one. The Tool Options panel on the left shows Ruler Options with Snap to grid and Snap to edge/vertex ticked. The status bar reads lx: 0.00000 ly: 2.72000 l: 2.72000."}

4. Measure one contact with its properties. Show only `licon1.drawing` (right-click,
   `Show Only Selected`), click `Select` in the toolbar, click one of the contact squares, and
   press `Q`. The `Object Properties` window shows the shape's layer and corners, and under them
   its `Width/height`. Close it with `Cancel`, and `Show All` again.

   ![Object Properties of one licon1 contact: Width/height 0.17000 and 0.17000.](../assets/img/ad104k-l01-05-contact-props.png){fig-alt="The Object Properties window. On the left, Boxes with one entry, 66/44 - Box(0.38,0.315;0.55,0.485). On the right, Box Properties on licon1.drawing - 66/44 - 66/44, with the Corners tab: lower left x 0.38000, y 0.31500, upper right x 0.55000, y 0.48500, centre 0.46500 and 0.40000, width and height 0.17000 and 0.17000. Ok and Cancel buttons at the bottom."}

5. Now look for something the cell doesn't have, a well tap. A tap is a contacted strip of
   diffusion doped the *same* type as the well under it and tied to a rail; its diffusion is
   drawn on `tap.drawing`. Source and drain contacts don't count as taps, because their
   diffusion is the opposite type to the well.
   ([What a layout is](../guide/what-a-layout-actually-is.md#diffusion-as-a-wire-and-tying-the-wells)
   explains what a tap is for.) Read down the `Layers` panel, which lists only the layers that
   have shapes.

**You should see** every item in step 1, 2.72 µm between the rails, a contact 0.17 × 0.17 µm,
and no `tap.drawing` row in the `Layers` panel, so no tap anywhere in the cell.

## Part 4: Measure the transistors

How wide and how long are the two transistors? You can work this out yourself, before any tool
extracts it for you.

1. Show only `diff.drawing`, click the lower diffusion (the NMOS's), and press `Q`. Its
   `Width/height` reads `0.67000` and `0.65000`. The poly stripe crosses this box from its
   bottom edge to its top edge, so the transistor's width W is the box's height, 0.65 µm. Write
   it down and close the window with `Cancel`.

2. Why is W the box's height and not its width?

   <details>
   <summary>Answer</summary>

   Current flows across the channel from source to drain, left to right here, under the poly.
   The width W is the channel's extent along the gate, at right angles to the current, which is
   the diffusion's height where the poly crosses it. The box's width, 0.67 µm, includes the
   source and the drain on either side of the gate.

   </details>

3. Do the same for the upper diffusion, the PMOS's, and write down its W.

4. Show only `poly.drawing`, click the stripe, and press `Q`. Poly is one polygon here, so the
   window lists its 8 corner points. Where the stripe crosses the diffusions its x runs from
   0.60 to 0.75, so the channel length L is 0.15 µm for both transistors.

   ![Polygon Properties of the poly stripe: eight points, x 0.60 and 0.75 along most of it.](../assets/img/ad104k-l01-06-poly-props.png){fig-alt="The Object Properties window showing Polygon Properties on poly.drawing - 66/20 - 66/20, with 8 points: 0.60000 0.10500, 0.60000 0.99500, 0.32000 0.99500, 0.32000 1.32500, 0.60000 1.32500, 0.60000 2.61500, 0.75000 2.61500, 0.75000 0.10500."}

5. Two of the points sit at x = 0.32. Why is L read where the poly crosses the diffusion, and
   not there?

   <details>
   <summary>Answer</summary>

   The transistor exists only where poly crosses diffusion
   ([What a layout is](../guide/what-a-layout-actually-is.md#where-the-transistor-is)).
   Everywhere else the poly is a wire. Between y = 0.995 and 1.325 it widens to the left, to
   x = 0.32, to make room for the input's contact, and that wider part is over no diffusion.

   </details>

6. Close the window and `Show All`.

**You should see** in your notes W = 0.65 µm for the NMOS, W = 1.00 µm for the PMOS, and
L = 0.15 µm for both. Part 8 checks your numbers against what the tools measure.

## Part 5: DRC under two rule sets

Does the foundry's cell pass DRC, and does the answer depend on the rule set?

1. Open the `Magic` menu. Its first entries run Magic's DRC, its extraction and netgen's LVS on
   the layout on screen, the same programs `make` runs. Choose `Run Magic DRC...`.

   ![The Magic menu: Run Magic DRC..., Check the visible area with Magic DRC, Extract with Magic..., LVS with netgen..., Check generated layers, Check ports, Rule differences, Settings....](../assets/img/ad104k-l01-07-magic-menu.png){fig-alt="KLayout's menu bar with the Magic menu open between Macros and Help. Its entries, in groups separated by lines: Run Magic DRC..., Check the visible area with Magic DRC; Extract with Magic..., LVS with netgen...; Check generated layers, Check ports; Rule differences, Settings...."}

2. The `Run Magic DRC (sky130A)` window has three fields. Set `Style` to `drc(full)`, `Mode` to
   `Flat: Magic's verdict on the flattened mask` and `Area` to `Whole cell`, and click `OK`.
   Magic calls a rule set a DRC *style*, which is why `make` later prints `default style` and
   `full style`: `drc(fast)` is the default rule set, and `drc(full)` the full one. The window
   keeps your last choices for the next run, so check `Style` and `Mode` every time you open it.

   ![The Run Magic DRC window set to drc(full), Flat and Whole cell.](../assets/img/ad104k-l01-08-drc-dialog.png){fig-alt="A window titled Run Magic DRC (sky130A). Style: drc(full). Mode: two radio buttons, Hierarchical: every cell, then the top cell, and Flat: Magic's verdict on the flattened mask, which is selected. Area: Whole cell. A note under them explains the modes. OK and Cancel buttons."}

3. A message box reports the result. It starts
   `Magic counts 3 DRC errors in sky130_fd_sc_hd__inv_1. The report has 5 error markers, 3 rules: LU.2 2, LU.3 2, nwell.4 1.`
   The 3 is Magic's own count, the one `make` prints. The 5 is the number of boxes that the
   report marks on the layout, and the two numbers differ because Magic can mark one violation
   with several boxes.

   ![The result message: Magic counts 3 DRC errors, and the report has 5 error markers, 3 rules: LU.2 2, LU.3 2, nwell.4 1.](../assets/img/ad104k-l01-09-drc-message.png){fig-alt="A message box titled Magic: Magic DRC with a warning icon. First line: Magic counts 3 DRC errors in sky130_fd_sc_hd__inv_1. The report has 5 error markers, 3 rules: LU.2 2, LU.3 2, nwell.4 1. Below it: Magic DRC (drc(full), flat) of sky130_fd_sc_hd__inv_1 on sky130A: 5 error boxes, 3 rules, in 1 cell. sky130_fd_sc_hd__inv_1: 5 error boxes; Magic's drc list count total 3 in the top cell. The report has 2 notes about the export (category Export, information). An OK button."}

4. Click `OK`. The `Marker Database Browser` opens in front of the drawing, just below the menu
   bar; drag it to the left by its title bar so you can see the cell. Under `Directory`, open
   `By Category`, then `Magic DRC`: it lists `nwell.4`, `LU.3` and `LU.2`. Open `nwell.4`, click
   its message, then click the marker in the `Markers` list. The drawing zooms to the error, and
   `Info` shows Magic's message, the styles that have the rule (`drc(full)` only), and the line
   of Magic's technology file that defines it. The `Export` category, in green, is information
   rather than an error: it lists layers in the file that Magic doesn't read.

   ![The Marker Database Browser beside the drawing: Magic DRC with nwell.4, LU.3 and LU.2, and the nwell.4 marker selected.](../assets/img/ad104k-l01-10-drc-browser.png){fig-alt="KLayout with the Marker Database Browser dragged to the left, below the menu bar. Its Directory shows By Cell, By Category open with Export in green (2 - all waived) and Magic DRC 5 (4) open, listing nwell.4 with its message selected, LU.3 2 (2) and LU.2 2 (2). The Markers list has one marker selected, and Info reads All nwells must contain metal-connected N+ taps (nwell.4) [sky130_fd_sc_hd__inv_1], Magic: All nwells must contain metal-connected N+ taps (nwell.4), In the styles: drc(full) (drc(full) only). To the right, the drawing has zoomed to the n-well, with a yellow marker box round it."}

5. Run `Magic → Run Magic DRC...` again with `Style` set to `drc(fast)`. The message now starts
   `No DRC errors in sky130_fd_sc_hd__inv_1.` Click `OK`, then `Close` in the browser.

6. The foundry's own cell fails the full rule set, and that's the answer we expect. Why does
   the full rule set find three violations in a cell that has been taped out hundreds of
   times?

   <details>
   <summary>Answer</summary>

   All three come from the same omission. The cell has no well tap, because the library puts its
   taps in a separate cell, and
   [Anatomy of a standard cell](../guide/anatomy-of-a-standard-cell.md#why-the-cell-has-no-well-tap)
   explains why it's done that way. `make` prints the same explanation under the three rule names
   in Part 8, where its output below shows `...`.

   </details>

**You should see** no errors under `drc(fast)`, and `nwell.4`, `LU.3` and `LU.2` under
`drc(full)`, where Magic counts 3 errors.

## Part 6: Extract the cell

What circuit does Magic pull out of the geometry?

1. Choose `Magic → Extract with Magic...`. Leave `Netlist` at `Netlist only` (the other choice
   adds parasitic capacitance, which Lab 05 is about) and click `OK`.

   ![The Extract with Magic window: Cell sky130_fd_sc_hd__inv_1, Netlist only selected.](../assets/img/ad104k-l01-11-extract-dialog.png){fig-alt="A window titled Extract with Magic (sky130A). Cell: sky130_fd_sc_hd__inv_1. Netlist: two radio buttons, Netlist only, which is selected, and With parasitic capacitance. OK and Cancel buttons."}

2. The message says `Magic extracted sky130_fd_sc_hd__inv_1 (netlist only).` and gives the file
   it wrote, `gds/sky130_fd_sc_hd__inv_1.magic.spice`, next to the GDS file. Click `OK`, then
   `Close` in the browser, which lists only the `Export` information this time. Behind it is a
   window with Magic's netlist:

   ```spice
   * NGSPICE file created from sky130_fd_sc_hd__inv_1.ext - technology: sky130A

   .subckt sky130_fd_sc_hd__inv_1 VPB VNB VGND VPWR A Y
   X0 Y A VGND VNB sky130_fd_pr__nfet_01v8 ad=0.169 pd=1.82 as=0.169 ps=1.82 w=0.65 l=0.15
   X1 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt ad=0.26 pd=2.52 as=0.26 ps=2.52 w=1 l=0.15
   .ends
   ```

   ![The window with Magic's netlist of sky130_fd_sc_hd__inv_1.](../assets/img/ad104k-l01-12-netlist.png){fig-alt="A window titled Magic's netlist of sky130_fd_sc_hd__inv_1, followed by the path of the .magic.spice file. It shows the netlist: the NGSPICE header line, .subckt sky130_fd_sc_hd__inv_1 VPB VNB VGND VPWR A Y, the nfet line X0 with w=0.65 l=0.15, the pfet_01v8_hvt line X1 with w=1 l=0.15, and .ends. A Close button at the bottom right."}

3. Count the ports; there are six. `A` and `Y` are the input and output, and `VPWR` and `VGND`
   are the supplies. What are `VNB` and `VPB`, and why are they pins?

   <details>
   <summary>Answer</summary>

   They're the bulk terminals, the fourth terminal on each device line. `VNB` is the NMOS body
   (the p-substrate) and `VPB` the PMOS body (the n-well). The cell exposes them as pins because
   it doesn't tie them to anything itself, since it has no well tap, as you found in Part 3.

   </details>

4. Find `w=0.65` and `w=1`. Nobody typed those numbers in; Magic got them by measuring the same
   diffusion boxes you measured in Part 4.

5. Find `pfet_01v8_hvt`. It tells you the PMOS is the high-threshold flavour, which you'll need
   to remember in Lab 03. Close the netlist window.

**You should see** two devices, six ports, and `w=0.65 l=0.15` on the NMOS.

## Part 7: LVS with netgen

Is the circuit Magic extracted the circuit the foundry says this cell is?

1. Choose `Magic → LVS with netgen...`. Click `Browse...` next to `Schematic`, double-click the
   `spice` folder, then `inv_1_sch.spice`. That file holds the cell's subcircuit, copied from
   the foundry's netlist of the whole library. The `Subcircuit` list fills with the
   subcircuits in the file, here only `sky130_fd_sc_hd__inv_1`.

   ![The LVS window with spice/inv_1_sch.spice in Schematic and sky130_fd_sc_hd__inv_1 in Subcircuit.](../assets/img/ad104k-l01-13-lvs-dialog.png){fig-alt="A window titled LVS of sky130_fd_sc_hd__inv_1 with netgen (sky130A). Schematic: a path ending in labs/lab-01-open-the-cell/spice/inv_1_sch.spice, with a Browse... button. Subcircuit: sky130_fd_sc_hd__inv_1. OK and Cancel buttons."}

   netgen compares two netlists and needs three things: the layout's netlist and its cell, the
   schematic's netlist and its subcircuit, and the PDK's setup file, which tells it how to
   compare SKY130's devices. The menu fills in the first from the layout on screen and the
   third from the PDK; the window asks you for the second.
   [Layout versus schematic (LVS)](../guide/lvs-asks-a-different-question.md) explains how it
   compares two netlists.

2. Click `OK`, or press Return.

3. The message says `sky130_fd_sc_hd__inv_1 matches sky130_fd_sc_hd__inv_1 in inv_1_sch.spice.`,
   with netgen's own verdict under it: `netgen: Circuits match uniquely. The layout matches.`
   Behind it is a window with netgen's full report, open at its end, where the last line reads
   `Final result: Circuits match uniquely.`

   ![The LVS message over netgen's report, which ends in Final result: Circuits match uniquely.](../assets/img/ad104k-l01-14-lvs-message.png){fig-alt="A window titled netgen's report: sky130_fd_sc_hd__inv_1 against sky130_fd_sc_hd__inv_1 in inv_1_sch.spice, showing the end of netgen's comparison: the subcircuit pins VGND, VNB, VPWR, VPB, A and Y listed for both circuits, Cell pin lists are equivalent, and Final result: Circuits match uniquely. Over it, a message box titled Magic: LVS with netgen reads sky130_fd_sc_hd__inv_1 matches sky130_fd_sc_hd__inv_1 in inv_1_sch.spice, then lvs: sky130_fd_sc_hd__inv_1 against sky130_fd_sc_hd__inv_1 in the inv_1_sch.spice path (sky130A): netgen: Circuits match uniquely. The layout matches."}

4. Click `OK`, `Close` the browser, and close the report window.

**You should see** `Circuits match uniquely.`, both in the message and on the last line of
netgen's report.

## Part 8: Run the checker

Do the tools, run in batch, measure the cell the way you did?

1. In the terminal, still in the lab folder, run the lab's checker:

   ```bash
   make
   ```

   It takes about 5 seconds (6.1 s with KLayout open, 10.6 s the first time in a new
   container) and prints:

   ```
   == magic: load, DRC, extract   (sky130_fd_sc_hd__inv_1)
   == netgen: layout vs the foundry's own netlist
   == klayout: the technology and libraries it loads

     THE FOUNDRY'S INVERTER, MEASURED BY YOUR TOOLS

     ok  cell width                              1.38 um   (reference 1.38)
     ok  cell height                             2.72 um   (reference 2.72)
     ok  DRC violations, default style                 0   (reference 0)
     ok  DRC violations, full style                    3   (reference 3)
     ok  devices extracted                             2   (reference 2)

         cell area  1.38 x 2.72 = 3.7536 um^2

     THE TWO TRANSISTORS IT FOUND
         X0  sky130_fd_pr__nfet_01v8          W=0.65  L=0.15   drain area 0.169 um^2
         X1  sky130_fd_pr__pfet_01v8_hvt      W=1  L=0.15   drain area 0.26 um^2

     LVS: Circuits match uniquely

     KLAYOUT, AS THIS TERMINAL STARTS IT
     ok  KLayout technology sky130A
     ok  KLayout library sky130_magic

     THE THREE THINGS THE FULL RULE SET COMPLAINS ABOUT
         All nwells must contain metal-connected N+ taps (nwell.4)
         P-diff distance to N-tap must be < 15.0um (LU.3)
         N-diff distance to P-tap must be < 15.0um (LU.2)
         ...

   PASS  Magic read the foundry's own layout, found zero violations under the
         default rule set and the three expected context rules under the full
         one, pulled two transistors out of the geometry, and netgen agreed
         they are the circuit the foundry says the cell is. KLayout starts
         with the sky130A technology and the plugin's sky130_magic library.
         Your toolchain is correct. Everything that goes wrong from here is
         your drawing, which is a much better problem to have.
   ```

   `make` runs Magic on the PDK's own copy of the cell, and netgen against the foundry's
   netlist of the whole library. It also starts KLayout in the background, the way this
   terminal starts it, and checks that it loads the `sky130A` technology and the plugin's
   `sky130_magic` library.

   If it stops or a number differs:

   | What you see | What it means |
   |---|---|
   | `BAD KLayout technology sky130A` or `BAD KLayout library sky130_magic`, and `FAIL` | `.designinit` didn't run in this terminal. Run `. /foss/designs/common/.designinit` and `make` again. |
   | `DRC violations, default style` is not 0 | The technology did not load. Check that `$PDK_ROOT` points at the PDKs (`/foss/pdks` in the workbench image). |
   | `Magic wrote no report. Read results/magic.log` | Magic didn't finish, so read the log. |
   | `netgen wrote no report. Read results/netgen.log` | The cause is usually `$PDK_ROOT` again. |
   | `magic: command not found` | You're not in the workbench container. |

2. Compare the two transistor lines with the W and L you measured in Part 4, the cell height
   with your ruler in Part 3, the two DRC counts with Part 5, and the LVS line with Part 7.

**You should see** `PASS`, and numbers that match yours: `W=0.65 L=0.15` and `W=1 L=0.15`, `0`
under the default rule set and `3` under the full one.

## Part 9: Browse the library

How does the library offer more drive strength for the same logic?

1. Count the cells in the library and list the inverters. The PDK keeps the library as one
   file per cell, for Magic:

   ```bash
   ls $PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/mag/ | wc -l
   ls $PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/mag/ | grep __inv_
   ```

   The first prints `446`. The second lists seven inverters: `inv_1`, `inv_2`, `inv_4`, `inv_6`,
   `inv_8`, `inv_12` and `inv_16`. They all have the same logic, and the drive strength goes up
   from each one to the next.

2. Open the whole library, which is one GDS file, in a second KLayout:

   ```bash
   klayout -n sky130A $PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/gds/sky130_fd_sc_hd.gds &
   ```

   Without `-e`, KLayout opens the file as a viewer, with only `Select`, `Move` and `Ruler+` in
   its toolbar. Wait until the file name shows in the title bar, then maximise the window by
   double-clicking its title bar.

3. The `Cells` panel at the top left lists every cell in the file, but at the workbench's
   screen size it is only two rows tall. Close the `Libraries` and `Tool Options` panels under
   it with the × at the right end of their title bars; `Cells` then fills the left column. Drag
   the column's right edge to the right until the cell names fit.

4. Show `inv_1`. Click in the cell list and type `sky130_fd_sc_hd__inv_1`: a search field opens
   above the list, and the list jumps to the cell. Press Return, right-click the highlighted row
   and choose `Show As New Top`. KLayout draws the cell to fill the window.

   ![The Cells panel with sky130_fd_sc_hd__inv_1 highlighted and its right-click menu open at Show As New Top.](../assets/img/ad104k-l01-15-klayout-menu.png){fig-alt="The left part of KLayout. The Cells panel fills the left column with a long list of sky130_fd_sc_hd cell names; sky130_fd_sc_hd__inv_1 is highlighted near the bottom, and a menu beside it lists Flat Cell List, Split Mode, Sorting, User Properties, Show As New Top, Hide, Show, Show All, Where am I? and Save Selected Cells As."}

5. Point at the top-right corner of the magenta outline, which is the cell's boundary, and read
   the `xy` numbers at the bottom right of the window. They're the pointer's position in µm,
   and the cell's lower-left corner is at 0, 0.

6. Before you look at `inv_8`, write down a prediction: is it taller than `inv_1`, wider, or
   both? Then show `sky130_fd_sc_hd__inv_8` the same way and read its corner. KLayout fits each
   cell to the window, so compare the numbers rather than the size on screen.

   ![inv_8 in KLayout, with the pointer on its top-right corner: xy reads about 4.14 and 2.72.](../assets/img/ad104k-l01-16-klayout-inv8.png){fig-alt="KLayout, maximised. On the left, the Cells panel lists the library's cells with sky130_fd_sc_hd__inv_8 highlighted. In the middle, the inv_8 layout: a wide cell with many poly fingers between two rails, inside a magenta outline. On the right, the Layers panel. The status bar names a polygon on li1.drawing under the pointer, and xy reads 4.13935 and 2.72215."}

   <details>
   <summary>Answer</summary>

   It's only wider. `inv_8` is about 4.14 µm wide against 1.38 for `inv_1`, and both are
   2.72 µm tall. Every cell in the library is 2.72 µm tall, and each step up in drive strength
   is the same logic with wider transistors
   ([Anatomy of a standard cell](../guide/anatomy-of-a-standard-cell.md#drive-strength)), so the
   extra area has to go sideways.

   </details>

**You should see** 446 cells, seven inverters, and the top-right corners at about 1.38, 2.72 for
`inv_1` and about 4.14, 2.72 for `inv_8`: the same height, and three times as wide.

## Part 10: Explore SiliWiz (optional)

This part runs in your browser and needs no setup. It takes about twenty minutes.

1. Open **<https://app.siliwiz.com/>**. [SiliWiz](../guide/siliwiz.md) describes the interface.
   Load the inverter from the **Preset** dropdown above the drawing area to see a finished
   example.
2. Open **LESSONS** (top right) and do the *nmos* lesson. Drag the cross-section cut line with the
   blue slider so that it passes through the middle of the poly stripe, and look at the
   cross-section: substrate, a thin oxide, poly on top, and doped regions on either side.
3. Now drag the cut so that it misses the poly. The cross-section becomes two doped regions with
   nothing joining them, because the transistor exists only where the poly crosses.
4. Move a contact until it hangs off the edge of the diffusion it sits on, and open the
   **CROSS SECTION & DRC** tab. SiliWiz's rules aren't SKY130's, but its complaint, "this thing
   does not surround that thing by enough", has the same shape as half the errors you'll fix in
   Lab 02.
5. Do the *parasitics* lesson. Stretch a metal wire longer and watch what happens to the
   simulated waveform. That's the argument of Lab 05, made in two minutes.

**You should see** the transistor appear and disappear in the cross-section as the cut moves on
and off the poly, and a DRC complaint as soon as the contact leaves its diffusion.

## Finishing

You're done when your own LVS in Part 7 ended in `Circuits match uniquely.`, and the W and L you
measured in Part 4 match the `W=` and `L=` that `make` prints for both transistors.

Questions:

- Why is a transistor's W the height of its diffusion box here, and not its width? Part 4,
  step 2 answers it.
- Why is L read where the poly crosses the diffusion? Part 4, step 5 answers it.
- Why does the full rule set find three violations in a cell that has been taped out hundreds of
  times? Part 5, step 6 answers it.

Submit: nothing for this lab.

Next on the Course path: read [Drawing in KLayout](../guide/drawing-in-klayout.md),
[Reading DRC errors](../guide/drc-is-a-conversation.md) and
[The full DRC rule set](../guide/the-rule-set-you-are-not-running.md), then do
[Lab 02: Break it on purpose](../labs/lab-02-break-it-on-purpose-overview.md).
