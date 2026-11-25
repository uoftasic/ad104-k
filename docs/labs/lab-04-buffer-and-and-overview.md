# Lab 04: A buffer and an AND gate

In this lab you'll build two more cells without drawing a single new transistor, because both are
made from cells that are already drawn: a buffer is two copies of the Lab 03 inverter, and an AND
gate is a NAND gate followed by the same inverter. The work is wiring the placed cells together
and giving the blocks their pins in KLayout, which is also what the rest of a chip is made of.
Then you build the inverter a third time, with Magic's device generator drawing the transistors
for you through the plugin's PCells.

Package: [`labs/lab-04-buffer-and-and/`](https://github.com/uoftasic/ad104-k/tree/main/labs/lab-04-buffer-and-and)

## Before you start

- Get [Lab 03](../labs/lab-03-draw-an-inverter-overview.md) to `PASS`.
- Read [Instances and hierarchy](../guide/cells-are-lego.md). This lab also uses
  [Stick diagrams](../guide/stick-diagrams.md),
  [Layout versus schematic (LVS)](../guide/lvs-asks-a-different-question.md) and
  [Drawing in KLayout](../guide/drawing-in-klayout.md).
- Open a terminal in `labs/lab-04-buffer-and-and`. You start KLayout from it, and run `make` and
  netgen in it.
- Open one layout per KLayout window in this lab. To move to another file, close KLayout
  (`File → Exit`) and start it again on that file. In our test runs, KLayout crashed when two
  layouts were open as tabs and a box was finished with the Box tool.

**Time:** about 3 hours, an estimate, not counting the optional Part 10. The full `make` took
10.3 s on a timed run, and nearly all of that is ngspice reading the SKY130 model library for the
truth-table simulation. `make layout` runs only the DRC and LVS part, which took 1.7 s, so use it
while you are wiring.

## Part 1: Look at the NAND

How is the NAND you were given wired, in silicon?

1. In the terminal in the lab folder, build the starting files:

   ```bash
   make scaffold     # two blocks, each with its two cells already placed
   ```

   ```
   wrote results/mag/my_inv.mag and results/mag/my_nand2.mag
   gds/my_buf.gds and gds/my_and2.gds reset to two placed cells
   ```

   Each GDS file holds a block and the cells it places. The inverter in both is the Lab 03
   reference inverter, not the one you drew, so this lab works on its own. Be careful with
   `make scaffold`: it **throws away your work in `my_buf` and `my_and2`**, so run it again only
   if you want to start over.

2. Start KLayout on the AND gate:

   ```bash
   klayout -e -n sky130A gds/my_and2.gds &
   ```

   Wait until the file name shows in the title bar, and maximise the window. If the placed cells
   show only as outlines with their names, choose `Display → Full Hierarchy` (`Shift+F`) to draw
   what is inside them. The NAND is on the left and the inverter on the right. The NAND comes
   already drawn, and `tcl/nand2.tcl` is the script that drew it, commented line by line.

3. Look at the NAND by itself. Click inside it, so that the status bar names
   `instance("my_nand2" …)`, and choose `Display → Descend Into` (`E`). KLayout now shows
   `my_nand2` alone, and the title bar ends in `[my_nand2]`.

4. Hide everything but the transistors' layers: in the Layers panel click `diff.drawing`,
   Ctrl-click `poly.drawing` and `licon1.drawing`, then right-click and choose
   `Show Only Selected`.

   ![The NAND with only diffusion, poly and contact cuts shown.](../assets/img/ad104k-l04-01-series-node.png){fig-alt="KLayout showing my_nand2 with only the diff.drawing, poly.drawing and licon1.drawing layers visible, and those three selected in the Layers panel on the right. Two red poly stripes cross a wide green p-diffusion at the top and a green n-diffusion strip at the bottom. The bottom strip has contact cuts only at its far left and far right; the top one has a third cut between the two gates."}

   *Two poly stripes cross one strip of n-diffusion, with cuts only at its far left and far right
   and nothing between the gates. The two NMOS are in **series**, and on silicon that means the
   drain of one and the source of the other are the same piece of doped silicon.*

   The PMOS above them are in **parallel**, with three contacts that alternate source, drain,
   source, and the middle one goes to `Y`.

5. Extract the NAND yourself: `Magic → Extract with Magic...`, `Netlist only`, `OK`. The
   extraction runs on the cell KLayout shows, so the dialog's `Cell` line reads `my_nand2`, and
   the netlist goes to `gds/my_nand2.magic.spice`. After the message, close the Marker Database
   Browser with its `Close` button to see the window with Magic's netlist.

   ![Magic's netlist of my_nand2.](../assets/img/ad104k-l04-02-nand-netlist.png){fig-alt="The window with Magic's netlist of my_nand2: the subcircuit line .subckt my_nand2 A B Y VPWR VGND, then four transistor lines X0 to X3, two of them sky130_fd_pr__nfet_01v8 lines that both contain a_300_260#, and .ends."}

   *Four transistor lines. The two NMOS lines share a node you never named.*

   ```spice
   X0 a_300_260# A VGND VGND sky130_fd_pr__nfet_01v8 ad=0.30875 pd=1.6 as=0.6175 ps=3.2 w=0.65 l=0.15
   X3 Y B a_300_260# VGND sky130_fd_pr__nfet_01v8 ad=0.65 pd=3.3 as=0.30875 ps=1.6 w=0.65 l=0.15
   ```

   `a_300_260#` is the shared diffusion between the two gates. You never gave it a name, so Magic
   made one up from its coordinates.

6. Put the view back: right-click in the Layers panel and choose `Show All`, then
   `Display → Ascend` (`Ctrl+E`).

Why is there no contact on the shared node between the two NMOS?

<details>
<summary>Answer</summary>

In series, the drain of one transistor is the source of the other, so on silicon they are the
same piece of diffusion, and the region between the two gates is itself the shared node. A
contact there would cost area and add junction capacitance to an internal node without gaining
you anything ([Stick diagrams](../guide/stick-diagrams.md#the-nand)).

</details>

**You should see** one n-diffusion strip under both NMOS gates with no cut between them, and
`a_300_260#` on two NMOS lines in `gds/my_nand2.magic.spice`.

## Part 2: Wire the buffer

What do the two inverters already share, and what is missing?

1. Close KLayout and start it on the buffer:

   ```bash
   klayout -e -n sky130A gds/my_buf.gds &
   ```

   `my_buf` places two `my_inv` cells side by side, with the block's own metal1 rails over the
   row, labelled `VGND` and `VPWR`. Both cells are 6.00 µm tall with their rails at the same
   heights, so the rails already abut into two continuous strips and the wells have merged. That
   means power is already connected, even though you haven't drawn anything yet. Draw the full
   hierarchy (`Shift+F`) if the cells show as outlines.

2. What's missing is the signal from the left inverter to the right one. Find the left
   inverter's output `Y`, the vertical li strip on the right of the cell that joins the two
   drains, and the right inverter's input `A`, the li square over its gate contact.

3. Draw one `li1.drawing` box that overlaps both: click `li1.drawing` in the Layers panel, press
   `R` with the pointer over the drawing, click one corner on the `Y` strip and the opposite
   corner on the `A` square. A click near an edge snaps to it. Keep the box at least 0.17 µm
   from every other li shape (`li.3`).

4. Check it: `Magic → Run Magic DRC...` with Style `drc(full)` and Mode `Flat`, `OK`. The
   message starts `No DRC errors in my_buf.` After the message, close the Marker Database
   Browser with its `Close` button, and click `Select` in the toolbar before you click in the
   drawing again.

   ![The buffer with its wire.](../assets/img/ad104k-l04-03-buf-wire.png){fig-alt="my_buf in KLayout with the full hierarchy drawn: two inverters side by side with their rails abutted, and one horizontal li box running from the left inverter's vertical output strip across the cell boundary to the right inverter's input square over its gate contact."}

   *One li box from the left inverter's `Y` strip to the right inverter's `A` square.*

**You should see** a single li box running from the left inverter's output to the right one's
input, which is all the wiring the buffer needs, and `No DRC errors in my_buf.`

## Part 3: Name the buffer's pins

How do you give the block, rather than the cells inside it, its own pins?

1. Check that you're drawing in `my_buf`: the Cells panel highlights `my_buf` and the title bar
   ends in `[my_buf]`. KLayout puts every new shape in the cell it shows, so if you descended
   into an inverter, press `Ctrl+E` first.

2. Name the input as you did in Lab 03, Part 7: click `li1.label - 67/5` in the Layers panel,
   press `T`, type `A` in the `Text` field of Tool Options, and click the centre of the left
   inverter's `A` square. Then draw a pin box under the text on `li1.pin - 67/16`, inside the
   square: press `R`, click the square's lower-left corner, press Tab, type the width, Tab, the
   height, and Return. The square is 0.37 × 0.37 µm, so a 0.37 × 0.37 µm box covers it exactly.

3. Do the same for the output: a text `X` on `li1.label` over the right inverter's `Y` strip,
   and a `li1.pin` box under it, inside the strip.

   The li under these pin boxes belongs to `my_inv`, not to `my_buf`. Does the block get the
   ports anyway?

   <details>
   <summary>Answer</summary>

   Yes. The text and the pin box are shapes of `my_buf` itself, and Magic reads them as a port of
   `my_buf` on the li underneath, which is the inverter's pin, so the port joins that net. When
   you run `make layout` in step 5, the `my_buf` row reads `match`, which netgen gives only when
   the block has its `A` and `X` ports.

   </details>

4. Save with `File → Save`. A file you opened from disk saves at once, with no dialog, and the
   `[+]` in the title bar goes away. `make` reads the saved file, so save before every check.

5. Run the layout checks in your terminal:

   ```bash
   make layout
   ```

   ```
     block      DRC default  DRC full   LVS                       contains
     --------------------------------   ------------------------  ----------------------------
     ok my_buf            0         0   match                     my_inv, my_inv
        my_and2           0         0   Top level cell failed pin matching  my_inv, my_nand2

   FAIL  my_and2 has no port called A, B, X. Its ports are: VGND VPWR.
   ```

**You should see** the `my_buf` row read `ok`, `0`, `0`, `match`. The `my_and2` row will keep
failing until you wire it in Part 4.

## Part 4: Build the AND gate

Can you find the AND gate's pins yourself?

1. Close KLayout and start it on `gds/my_and2.gds`. It places `my_nand2` on the left and
   `my_inv` on its right, with the block's rails drawn and labelled the same way as in `my_buf`.

2. Find the NAND's output and the inverter's input on screen, as in Part 2: the NAND's `Y` is the
   li strip that comes down its right-hand side to the NMOS drain. Join them with one
   `li1.drawing` box, and run `Magic → Run Magic DRC...` (`drc(full)`, `Flat`).

3. Texts and pin boxes, with the recipe from Part 3: `A` on the left one of the NAND's two input
   squares, `B` on the right one, and `X` on the inverter's output strip. In `tcl/nand2.tcl`, the
   `A` and `B` li lines are the ones that draw the two squares. Part 6 shows what netgen says
   when the two names are swapped.

4. `File → Save`, then `make layout`.

**You should see** both rows read `ok`, with `0`, `0` and `match`, and `make layout` ending in
`PASS  Both blocks are clean under both rule sets and netgen agrees they are what the schematic says.`

## Part 5: Check and simulate the AND gate

Does the AND gate match its schematic, and does it really AND?

1. With `my_and2` open, run `Magic → LVS with netgen...`. The `Schematic` field has the focus:
   type `spice/cells_sch.spice` (or pick it with `Browse...`), and `Subcircuit` fills in with
   `my_and2`. Click `OK`. The message starts `my_and2 matches my_and2 in cells_sch.spice.`

2. Close the Marker Database Browser and read netgen's report in the window behind it, which
   opens at its end.

   ![netgen's report for my_and2.](../assets/img/ad104k-l04-04-and2-netgen.png){fig-alt="The window with netgen's report: the pin table of my_nand2, then the subcircuit summary of my_and2 listing my_inv (1) and my_nand2 (1), Number of devices: 2 and Number of nets: 6, Netlists match uniquely, the pin table of my_and2 with A, B, X, VPWR and VGND on both sides, and Final result: Circuits match uniquely."}

   *netgen compares the hierarchy from the bottom up: `my_nand2` and `my_inv` first, then
   `my_and2` built from one of each.*

3. Before you simulate, write down the output `X` you expect for each of the four input rows.

4. Run the full check:

   ```bash
   make
   ```

   This extracts both blocks, runs LVS on them against `spice/cells_sch.spice`, and then
   simulates the AND gate's truth table on the **extracted layout, with parasitics**:

   ```
   == ngspice: the four rows of the truth table
      testbench built for port order: A B X VGND VPWR

     TWO BLOCKS, BUILT OUT OF CELLS

     block      DRC default  DRC full   LVS                       contains
     --------------------------------   ------------------------  ----------------------------
     ok my_buf            0         0   match                     my_inv, my_inv
     ok my_and2           0         0   match                     my_inv, my_nand2

     THE AND GATE, SIMULATED

         ok  A=0  B=0   X = 0.000000 V   (expected 0.0)
         ok  A=0  B=1   X = 0.000000 V   (expected 0.0)
         ok  A=1  B=0   X = 0.000001 V   (expected 0.0)
         ok  A=1  B=1   X = 1.800000 V   (expected 1.8)

   PASS  A buffer and an AND gate, both clean under both rule sets, both
         matching their schematics, and the AND gate really does AND.
   ```

The AND gate you just simulated has six transistors, and you didn't draw any of them in this lab.

`src/mktb.py` generates the testbench **around your netlist's own port order**, instead of
assuming one, and `make` prints that order on its `testbench built for port order:` line. A
testbench that connected the terminals in the wrong order would give a wrong answer without
raising any error.

**You should see** `my_and2 matches my_and2 in cells_sch.spice.` from your own LVS run, then all
four truth-table rows marked `ok`, and `PASS`.

## Part 6: Meet the pin-swap message

What does netgen say when the circuit is right but two names are on the wrong shapes?

This time you run netgen yourself, in the terminal. The menu's LVS runs the same program.

1. With `my_and2` open, run `Magic → Extract with Magic...`, `Netlist only`, `OK`. It writes
   `gds/my_and2.magic.spice`, which holds `my_inv`, `my_nand2` and `my_and2`.

2. In your terminal, compare the NAND inside that netlist with a schematic that has `A` and `B`
   exchanged, `spice/swapped_sch.spice`:

   ```bash
   netgen -batch lvs "gds/my_and2.magic.spice my_nand2" "spice/swapped_sch.spice my_nand2" $PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl
   ```

   `-batch lvs` runs one comparison and exits. The first argument is your extracted netlist and
   the cell in it to compare, the second is the schematic file and the subcircuit to compare it
   with, and the third is the SKY130 setup file, which tells netgen which device parameters to
   compare. Near the end of netgen's output, the terminal prints `Final result:` and, on the
   next line, `Top level cell failed pin matching.` (`comp.out`, in the next step, has the two on
   one line.)

3. netgen writes the whole comparison to `comp.out` in the folder you ran it from. Print it and
   read the end:

   ```bash
   cat comp.out
   ```

   ![netgen's pin table](../assets/img/ad104k-l04-05-netgen-swapped.png){fig-alt="A terminal showing the end of comp.out: the subcircuit summary for my_nand2 with 4 devices and 6 nets on both sides, the line Netlists match uniquely, a pin table in which B and A are marked Mismatch, and Final result: Top level cell failed pin matching."}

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
   ---------------------------------------------------------------------------------------
   Cell pin lists for my_nand2 and my_nand2 altered to match.
   Device classes my_nand2 and my_nand2 are equivalent.

   Final result: Top level cell failed pin matching.
   ```

4. Read the report as two separate statements, which don't contradict each other:

   - **the topology is right**: all four devices are wired exactly as the schematic says
   - **two names are on the wrong shapes**: netgen had to swap `A` and `B` to make the match work

Why will nothing else in the flow notice this?

<details>
<summary>Answer</summary>

A NAND is logically symmetric in its inputs, so with `A` and `B` swapped both simulation and DRC
still pass. What the swap does get wrong is the timing model, because in a series stack the
input nearer the output is faster than the one nearer ground.

</details>

Here the swap is in `spice/swapped_sch.spice`, so your layout needs no change. When netgen
reports a pin swap on your own cell, swap the two texts in the layout rather than the pin names
in the schematic.

The menu can make the same comparison: descend into the NAND (`E`), then
`Magic → LVS with netgen...` with `spice/swapped_sch.spice`. Its message says
`my_nand2 does not match my_nand2 in swapped_sch.spice. The report marks pins: 2.`

**You should see** `Netlists match uniquely` and `failed pin matching` in the same report.

## Part 7: Let the generator draw the transistors

What does Magic's device generator draw for you?

So far every transistor in this course was drawn shape by shape. The plugin's `sky130_magic`
library has a PCell for each of Magic's devices, drawn by Magic's own generator from a few
numbers. In this part and the next two you build the same inverter again from them, in a new
cell, `my_inv_gen`: Wn 0.65 µm, Wp 1.00 µm (high-Vt), L 0.15 µm.

1. Close KLayout and start it with no file:

   ```bash
   klayout -e -n sky130A &
   ```

2. Choose `File → New Layout`. Set `Technology` to `sky130A - SkyWater 130nm technology`,
   `Top cell` to `my_inv_gen` and `Initial window size` to 8 µm, and click `OK`.

   ![The New Layout dialog.](../assets/img/ad104k-l04-06-new-layout.png){fig-alt="The New Layout dialog with Technology sky130A - SkyWater 130nm technology, Top cell my_inv_gen, Database unit 0.001, Initial window size 8 and an empty Initial layer(s) field."}

   *A new, empty layout with the sky130A technology and the top cell `my_inv_gen`.*

3. Save it under its name now: `File → Save As`, type `gds/my_inv_gen.gds` in the file name and
   press Return. The `Save Layout Options` dialog opens; click `OK`. From now on `File → Save`
   saves with no dialog.

4. The Layers panel is empty, because it hides layers with no shapes. Right-click in it and
   untick `Hide Empty Layers`.

5. Click `Instance` in the toolbar. Its options are in the Tool Options panel, which is too
   narrow for them: drag the panel's right edge to widen it. On the `Instance` tab, open the
   `Library` list and pick
   `sky130_magic - sky130A devices generated by Magic (73 PCells: 60 devices, 13 box-paint generators)`.

   ![The Library list.](../assets/img/ad104k-l04-07-library-combo.png){fig-alt="The Library list open in the Instance tab, with Local (no library), Basic - Basic layout objects, DEFAULT, sky130_magic - sky130A devices generated by Magic (73 PCells: 60 devices, 13 box-paint generators) and skywater130 - sky130 Pcells."}

   *`sky130_magic` is the plugin's library. `skywater130` is the PDK's own PCells, which this
   course doesn't use.*

6. Click the magnifier beside `Cell`. In the `Select Cell` window, type
   `sky130_fd_pr__nfet_01v8` in `Filter`, check that it is the highlighted row, and click `Ok`.

7. Open the `PCell` tab. Set `Finger width` to 0.65, leave `Length` at 0.15 and `Fingers` at 1.
   Then see what the generator does with a value it can't draw: type 0.1 in `Length` and press
   Tab. The field goes back to 0.15 and a warning sign appears beside it. Hold the pointer over
   the sign to read Magic's reason.

   ![The PCell tab with Magic's correction.](../assets/img/ad104k-l04-08-length-warning.png){fig-alt="The PCell tab with Finger width 0.65 and Length 0.15, a yellow warning sign beside Length and its tooltip reading Magic's dialog shows 0.15 (entered 0.1): Mos length must be >= 0.15 um. Below are M, Fingers, the coverage fields and the check boxes, with Add guard ring, the guard ring contacts, Add top gate contact and Add bottom gate contact ticked."}

   *`Magic's dialog shows 0.15 (entered 0.1): Mos length must be >= 0.15 um`. The form keeps the
   value Magic's own device dialog would show. The ticked boxes include both gate contacts and
   the guard ring.*

   Leave the check boxes as they are.

8. Click in the drawing where the NMOS should go. The device's centre lands where you click.

9. Back on the `Instance` tab, click the magnifier again, clear the `Filter` field (it keeps
   what you typed last), type `sky130_fd_pr__pfet_01v8_hvt`, the high-Vt device that Lab 03's
   schematic asks for, and click `Ok`. On the `PCell` tab set `Finger width` to 1. Click above
   the NMOS, straight above its centre, so that in Part 9 you can join the two gates with a
   straight wire. Leave room: with their guard rings the NMOS is 2.00 µm wide and 2.64 µm tall,
   and the PMOS 2.11 × 3.19 µm. In our run the two guard rings ended up about 0.9 µm apart.

10. Press Escape, click `Select` in the toolbar, and press `Shift+F`. Until then each device shows
    as an empty frame with its name.

    ![The two placed PCells.](../assets/img/ad104k-l04-09-placed.png){fig-alt="The two PCell transistors in KLayout with the full hierarchy drawn: the high-Vt PMOS at the top inside its n-well and guard ring, and the NMOS below inside its guard ring, each with a gate contact pad above and below its gate."}

    *The PMOS above the NMOS, each inside its guard ring, with a gate contact at each end of its
    gate.*

11. `File → Save`.

**You should see** two transistors, the PMOS above the NMOS, each inside its own guard ring.

## Part 8: Change the devices' gate contacts

What does DRC say about the two devices, and how do you change a device after placing it?

1. `Magic → Run Magic DRC...` (`drc(full)`, `Flat`). With your two devices placed apart, the
   message starts `Magic counts 12 DRC errors in my_inv_gen. The report has 12 error markers, rule met1.6.`
   In the Marker Database Browser, open `By Category`, then `Magic DRC`, then the rule, and click
   a marker. The other two categories, `Export` and `Magic said`, are in green because what they
   list is information rather than errors
   ([Reading DRC errors](../guide/drc-is-a-conversation.md) explains both).

   ![The met1.6 markers.](../assets/img/ad104k-l04-10-met16.png){fig-alt="The Marker Database Browser on my_inv_gen: By Category open with Export (6 - all waived), Magic said (1 - all waived) and Magic DRC 12 (11) with its one rule selected, the first of 12 markers selected, and the Info pane reading Metal1 minimum area < 0.083um^2 (met1.6) [my_inv_gen], In the styles: drc(fast), drc(full), drc(routing)."}

   *`Metal1 minimum area < 0.083um^2 (met1.6)`, twelve times.*

   Each device has a gate contact at the top of its gate and another at the bottom, and each
   contact has a small metal1 pad, 0.29 × 0.23 µm. On its own that pad is below metal1's minimum
   area, 0.083 µm² (`met1.6`). Magic counts three errors for each of the four pads. The pads you
   wire to something will grow, and the others have to go.

2. Decide which pads you will use. The gates are joined by a metal1 wire from one device to the
   other, so the NMOS's top pad and the PMOS's bottom pad face each other and are the ones to
   keep. The NMOS's bottom pad and the PMOS's top pad would only ever be loose metal.

3. Change the PMOS: close the browser, click `Select`, click the PMOS, and press `Q`. The
   `Object Properties` window opens on the instance, with a `PCell parameters` tab that holds the
   same fields as the PCell tab. Untick `Add top gate contact` and click `Ok`.

   ![Editing the placed PMOS.](../assets/img/ad104k-l04-11-instance-props.png){fig-alt="The Object Properties window on the PMOS instance: Instance Properties with Cell sky130_fd_pr__pfet_01v8_hvt and Library sky130_magic, the PCell parameters tab with Finger width 1, Length 0.15, M 1, Fingers 1, the coverage fields, the guard ring boxes ticked and Add top gate contact unticked, and Ok and Cancel at the bottom."}

   *`Q` on a placed device opens its parameters. Untick the gate contact you won't use.*

4. Do the same on the NMOS, and untick `Add bottom gate contact` there (scroll down the list to
   reach it).

5. `Magic → Run Magic DRC...` again. The message starts
   `Magic counts 6 DRC errors in my_inv_gen. The report has 6 error markers, rule met1.6.` They
   are on the two pads you kept, which stay loose until you wire them in Part 9.

When an option changes, the generator draws the device again and centres the new drawing on the
same point, so its shapes can move. Make these changes before you wire, and if you change a
device later, check every wire that touched it.

**You should see** Magic counting 12 errors before the changes and 6 after them, and only
`met1.6` under `Magic DRC` in the browser.

## Part 9: Wire and check the generated inverter

Can you finish the inverter around the generator's two devices?

Each device has two metal1 strips, one on each side of its gate, over li strips on its source
and drain contacts, and a guard ring around it. The PCell tab's `Full metal guard ring` covers
the ring with li, so the ring's top layer is li and metal1 can cross it. Wire them like this:

| Net | What to draw | Rules to respect |
|---|---|---|
| `A` | `met1.drawing` from the NMOS's top gate pad to the PMOS's bottom gate pad | metal1 at least 0.14 µm wide (`met1.1`) and 0.14 µm from other metal1 (`met1.2`) |
| `Y` | `met1.drawing` joining the left-hand strip of the NMOS to the left-hand strip of the PMOS, round the outside of the devices | the same |
| sources | `li1.drawing` from each device's right-hand strip to its own guard ring | li at least 0.17 µm wide (`li.1`) and 0.17 µm from other li (`li.3`) |
| `VGND` | a `met1.drawing` rail along the bottom, over the NMOS guard ring's bottom li strip, with an `mcon.drawing` cut between the two | an `mcon` is exactly 0.17 × 0.17 µm; the rail covers it by at least 0.03 µm on every side (`met1.4`) and 0.06 µm on both sides of one axis (`met1.5`) |
| `VPWR` | the same along the top, over the PMOS guard ring's top li strip | the same |

1. Draw the metal1 and li boxes with the Box tool, and each `mcon` with a typed size: click its
   lower-left corner on the guard ring's li strip, Tab, 0.17, Tab, 0.17, Return.

2. Name the ports on metal1, with a text and a pin box each as in Part 3, but in the other
   order. For each of `A`, `Y`, `VGND` and `VPWR`, first draw a `met1.pin - 68/16` box on that
   net's metal1, as wide as the wire and about 0.5 µm long, then click `met1.label - 68/5`,
   press `T` and place the text in the middle of the box. A click near a shape snaps to it, so in
   Part 3 the pin box's corner landed on the li square's corner. A pin box's corner clicked near
   a text snaps onto the text the same way. When we placed the texts first, Check ports found
   one text just outside its box and two pin boxes with no text.

3. Check the ports: `Magic → Check ports`. The message reads
   `No port findings in my_inv_gen. The 8 texts inside device cells are information: only KLayout's flat LVS joins nets by them.`
   Those 8 texts are inside the generator's devices. The note is about KLayout's own LVS, which
   this course doesn't use; the menu's LVS, Magic's extraction and netgen, matches with them in
   place in step 5. If the message names one of your texts, or a pin box with no text, click the
   text that belongs in that box, press Delete, zoom in with the mouse wheel, and place the text
   again in the middle of the box.

4. `Magic → Run Magic DRC...` (`drc(full)`, `Flat`) until the message starts
   `No DRC errors in my_inv_gen.`, then once more with Style `drc(fast)`, the default rule set,
   which `make gen` checks too. Then `Magic → Check generated layers`: the message starts
   `No generated-layer findings in my_inv_gen.` The PCells carry the implants Magic generates,
   so you drew none. If it reports vertices off Magic's grid instead, a corner has landed between
   Magic's 5 nm grid points. In our runs the off-grid corners were on pin boxes that had snapped
   onto texts. Delete that box and draw it again with its corner on a wire's edge.

5. `Magic → LVS with netgen...`, Schematic `spice/my_inv_gen_sch.spice`, Subcircuit
   `my_inv_gen`, `OK`. The message starts `my_inv_gen matches my_inv_gen in my_inv_gen_sch.spice.`,
   and netgen's report, behind the Marker Database Browser, ends in
   `Final result: Circuits match uniquely.`

   ![The wired generated inverter.](../assets/img/ad104k-l04-12-gen-wired.png){fig-alt="The generated inverter in KLayout after the wiring: the PMOS at the top and the NMOS at the bottom, each inside its guard ring; a metal1 rail across the top labelled VPWR and one across the bottom labelled VGND; a vertical metal1 wire labelled A joining the two gate pads in the middle; a metal1 wire labelled Y running down the left side from the PMOS's left strip to the NMOS's left strip; a short li strap from each device's right strip to its guard ring; and a hatched pin box under each of the four texts."}

   *One way to wire it: `A` between the gate pads, `Y` round the left side, a rail over each
   guard ring, and a pin box under each text.*

6. `File → Save`, then check it in your terminal:

   ```bash
   make gen
   ```

   ```
     THE GENERATED INVERTER, my_inv_gen

         transistors            2   (1 n, 1 p)
           sky130_fd_pr__pfet_01v8_hvt      W=1  L=0.15
           sky130_fd_pr__nfet_01v8          W=0.65  L=0.15

         ports                  A Y VGND VPWR

         DRC, default rule set  0
         DRC, full rule set     0

         LVS                    Circuits match uniquely.

         layers check           F1 0, F2 0, F3 0, F4 0

   PASS  Two generated transistors, the right flavours, W and L, four ports,
         zero DRC violations under both rule sets, and netgen agrees it is
         the inverter.
   ```

   The `layers check` line is the same check as `Magic → Check generated layers`. Your
   transistors and ports can come out in another order: `make` lists them in the order Magic
   reads them from your file.

How does the generator's drain area compare with your Lab 03 cell's? Run
`Magic → Extract with Magic...` (`Netlist only`) on `my_inv_gen` and open
`gds/my_inv_gen.magic.spice`. Each generated device is a subcircuit of its own, named after the
device with `__kmp_` and a code added (`sky130_fd_pr__nfet_01v8__kmp_851af8de`), and its one
transistor line is inside it. Find `ad=` on the two transistor lines, and on the ones in Lab 03's
netlist, `../lab-03-draw-an-inverter/gds/my_inv.magic.spice`, and write both pairs down.
[Lab 05](../labs/lab-05-what-it-costs-overview.md), Part 9, sets the generator's numbers beside
the foundry's.

<details>
<summary>Answer</summary>

The generator's NMOS has `ad=0.1885` and its PMOS `ad=0.29`, against 0.715 and 1.1 in the
Lab 03 reference cell; your own Lab 03 cell's depend on how long you drew its diffusions. `ad`
is the drain's length times W. The generator runs each drain only as far past the gate as its
contact needs, 0.29 µm, where the Lab 03 reference runs it 1.10 µm.

</details>

**You should see** `No port findings`, `No DRC errors` and `No generated-layer findings` in
`my_inv_gen`, netgen's report ending in `Circuits match uniquely.`, and `make gen` ending in
`PASS`.

## Part 10: Take away the block's rails (optional)

What makes the block's supply ports: its rails, or its texts and pin boxes?

1. Start KLayout on `gds/my_buf.gds`. Click the bottom rail, so that the status bar names a box on
   `met1.drawing` in `my_buf`, and press Delete. Do the same for the top rail. The inverters' own
   rails are left untouched, and so are the block's `VGND` and `VPWR` texts and their pin boxes.

2. `File → Save`, then `make layout`. The `my_buf` row still reads `ok`, `0`, `0`, `match`. Why
   does the block keep its supply ports without rails of its own?

   <details>
   <summary>Answer</summary>

   The texts and pin boxes are what make the ports, and they still sit over metal1: the
   inverters' rails, which abut into one strip under each of them. As with `A` and `X` in Part 3,
   a pin box of the block makes a port on whatever metal is under it, in whichever cell that
   metal is.

   </details>

3. Now delete the `VGND` and `VPWR` texts and their `met1.pin` boxes: click on one, check the
   status bar, press Delete, and repeat until all four are gone. Save, and run `make layout`:

   ```
        my_buf            0         0   Top level cell failed pin matching  my_inv, my_inv

   FAIL  my_buf has no port called VGND, VPWR. Its ports are: A X.
   ```

4. Put the ports back without the rails: a `met1.label` text `VGND` over the bottom rail and
   `VPWR` over the top one, each with a `met1.pin` box under it, inside the rail (a 0.25 µm
   square works). Save, and run `make layout` again.

**You should see** `ok` with the rails gone, `my_buf has no port called VGND, VPWR` with the
texts and pin boxes gone too, and `ok` again once they are back.

## Finishing

You're done when `make` ends in `PASS` on the two blocks you wired and named (both clean under
both rule sets, both `match` in LVS, and all four truth-table rows `ok`), and `make gen` ends in
`PASS` on the inverter you built from the generator's PCells.

Questions:

- Why is there no contact on the shared node between the two NMOS in the NAND? Part 1 answers it.
- Why do a text and a pin box over the inverter's li give `my_buf` an `A` port? Part 3 answers
  it.
- netgen reported `Netlists match uniquely` and `failed pin matching` together in Part 6. What is
  right, and what is wrong? Part 6 answers it.

Submit: nothing for this lab.

## Going further (optional)

`make ref` and `make refcheck` build and check the reference blocks and the reference generated
inverter. The package's
[`solutions/README.md`](https://github.com/uoftasic/ad104-k/tree/main/labs/lab-04-buffer-and-and/solutions)
discusses three decisions in the blocks, and `src/build_inv_gen_ref.py` builds the reference
generated inverter in KLayout from the same PCells you placed.

Next on the Course path: read [Area, parasitics and delay](../guide/what-your-drawing-costs.md),
then do [Lab 05: What it costs](../labs/lab-05-what-it-costs-overview.md).
