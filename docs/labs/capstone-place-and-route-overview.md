# Capstone: Place and route

You'll place four standard cells in a row, route three wires between them by hand in KLayout, and
then measure how fast you can clock what you built. This is the job a place-and-route tool does,
at a scale you can hold in your head, so that when you watch a tool do it for a hundred thousand
cells you know what you are looking at.

Package: [`labs/capstone-place-and-route/`](https://github.com/uoftasic/ad104-k/tree/main/labs/capstone-place-and-route)

## Before you start

- Finish Labs 01–05. This lab uses the ruler and Show Only Selected from Lab 01, editing a box with
  `Q` and the Box tool with a typed size from Lab 02, the Text tool, pin boxes and Check ports from
  Lab 03, the Instance tool and `Shift+F` from Lab 04, and the Magic menu's DRC, extraction and LVS
  from Lab 01, without explaining them again.
- Read [Routing by hand](../guide/routing-by-hand.md) and
  [What sets the clock frequency](../guide/why-the-clock-cannot-go-faster.md).
  [Instances and hierarchy](../guide/cells-are-lego.md) covers placing cells.
- Keep the [DRC error decoder](../reference/drc-error-decoder.md) open in another tab.

**Time:** about 3.5 hours, an estimate, and about half of that goes on routing. `make layout` runs
only DRC and LVS and takes about 1.2 s, so it's the one to use while you route. The full `make`
adds the timing simulation and takes about 13 seconds (12.5 to 13.5 s on five timed runs).

The circuit:

```
   Q  = DFF(CLK, D)          sky130_fd_sc_hd__dfxtp_1
   n1 = Q  AND A             sky130_fd_sc_hd__and2_0
   n2 = n1 AND B             sky130_fd_sc_hd__and2_0
   Y  = BUF(n2)              sky130_fd_sc_hd__buf_1
```

That's a flip-flop, two AND gates and a buffer. Together they make a register bit with some logic
after it, which is the most common four-cell cluster in any synchronous chip. Because it has a
clock, the timing question at the end of the lab is a real one.

You'll use one terminal, in `labs/capstone-place-and-route`, where you start KLayout and run
`make`.

## Part 1: Look at the placement

What does a row of four standard cells look like before you wire anything?

1. Go into the lab package and lay down the placement:

   ```bash
   cd labs/capstone-place-and-route
   make scaffold     # four cells placed, nothing wired
   ```

   Be careful with `make scaffold`, because it **throws away your routing**. Use it now, and
   after that only when you want to start over.

   It places the four cells at x = 0, 7.36, 9.66 and 11.96. Those numbers are a running total of
   the cells' widths, which come from each cell's `FIXED_BBOX` property. Every cell in the library
   is 2.72 µm tall with its rails at the same heights, so the rails abut into two continuous
   strips and the wells merge. At this scale placement is just arithmetic: `tcl/place.tcl` is
   four `getcell` calls, and Magic writes the result to `gds/datapath.gds`.

2. Open the block in KLayout:

   ```bash
   klayout -e -n sky130A gds/datapath.gds &
   ```

   Wait until the file name shows in the window title, then maximise the window. KLayout draws
   each cell as an outline with the cell's name, because it shows only the top level of the
   hierarchy.

3. Draw every level: `Display → Full Hierarchy` (`Shift+F` with the pointer over the layout).

4. Find where the row ends. Press `K` for the ruler and point at the lower-right corner of the
   bottom rail, without clicking: the ruler's snap pulls the pointer onto the corner, and the
   status bar's `xy` reads `13.34000 -0.24000`. That x is the last cell's x plus its width,
   11.96 + 1.38 = 13.34. You'll need it in Part 5. Press `Escape` to leave the ruler.

5. Before you run DRC on the bare placement, predict the count under each rule set and write both
   numbers down. The foundry's inverter in Lab 01 is a clue.

6. Run DRC under both rule sets with `Magic → Run Magic DRC...`, Mode Flat and Area Whole cell:
   - Style `drc(fast)`, the checker's default rule set. The message says
     `No DRC errors in datapath.`
   - Style `drc(full)`. The message starts:

     ```
     Magic counts 32 DRC errors in datapath. The report has 62 error markers, 3 rules: LU.2 31, LU.3 30, nwell.4 1.
     ```

     Magic's own count, 32, is the number `make` prints. The 62 is the number of markers, which
     is larger because Magic can draw several markers for one violation.

   In the Marker Database Browser, open By Cell → `[datapath]` → `Magic DRC`: the three rules are
   listed, and every marker is in your block, none in the library cells. Select a rule's message
   to read it in the Info pane. The picture shows the browser maximised; double-click its title
   bar to maximise it.

   ![The Marker Database Browser, maximised: By Cell open with [datapath], under it Export and Magic DRC, which lists nwell.4, LU.3 and LU.2; the nwell.4 message is selected and the Info pane reads All nwells must contain metal-connected N+ taps (nwell.4), In the styles: drc(full) (drc(full) only)](../assets/img/ad104k-cap-01-drc-full.png)

   *The bare placement under `drc(full)`. Info says `nwell.4` is in `drc(full)` only, which is why
   `drc(fast)` found nothing.*

7. Close the browser. Until Part 5, check your routing with `drc(fast)`: a marker under
   `drc(fast)` is one of your mistakes and not one of the 32 tap errors.

8. Run the checker in your terminal:

   ```bash
   make layout
   ```

   ```
     YOUR BLOCK

         outline                13.72 x 3.20 um   =  43.90 um2
         cells placed           2 x and2_0, 1 x buf_1, 1 x dfxtp_1
         cells in the row       and2_0, buf_1, dfxtp_1
         ports                  (none)
         DRC, default rule set  0
         DRC, full rule set     32
         LVS                    Netlists do not match

         rules broken:
           All nwells must contain metal-connected N+ taps (nwell.4)
           P-diff distance to N-tap must be < 15.0um (LU.3)
           N-diff distance to P-tap must be < 15.0um (LU.2)
   ```

   The same geometry gives zero violations under one rule set and thirty-two under the other,
   before you have drawn a single wire. You'll fix the thirty-two in Part 5.

**You should see** `No DRC errors in datapath.` under `drc(fast)` and the three rules under
`drc(full)` in KLayout, and `DRC, default rule set 0` and `DRC, full rule set 32` from
`make layout`.

## Part 2: Check what is above each cell

Where can your metal1 go without hitting metal1 that is already inside a cell?

`and2_0` and `buf_1` contain metal1 only in their rails, but **`dfxtp_1` has metal1 inside the
cell as well**, and your routing has to keep clear of it.

1. In the Layers panel, right-click `met1.drawing - 68/20` and choose Show Only Selected. Only
   metal1 is drawn now: the two rails, and two long horizontal straps across the middle of
   `dff0`.

   ![KLayout with only met1.drawing shown, zoomed on the left of the row: the two rails at the top and bottom, the flip-flop's two horizontal metal1 straps between them, and a ruler across the upper strap's left end](../assets/img/ad104k-cap-02-met1-only.png)

   *Only metal1: the rails, and the flip-flop's two internal straps between them. The ruler
   measures the upper strap's height.*

2. Read each strap's lower and upper edge. Zoom in with the mouse wheel, press `K`, and click the
   strap's lower edge, then its upper edge: the ruler snaps to the edges and reads the strap's
   height, and the status bar's `xy` shows where each click landed. The straps run at
   y = 1.415–1.645 and y = 1.755–1.985. (Pointing at a strap only names the cell, `dfxtp_1`, in
   the status line; the ruler is what reads the edges.)

3. Clear the ruler with `Shift+K`, then right-click in the Layers panel and choose Show All.

4. The obvious place for the `D` input's via is at the D pin, around y ≈ 1.19. Work out what
   a metal1 pad there would do next to the straps (`met1.2` is metal1 spacing, 0.14 µm), and
   where else on the D pin you could land instead.

   <details>
   <summary>Answer</summary>

   A pad at the label would sit 0.07 µm from a strap, which breaks `met1.2`. The D pin's li shape
   runs all the way down to y = 0.715, so you can take the via down there instead. Finding
   somewhere else on the same pin to land is the routing move you'll make most often.

   </details>

**You should see** the two straps with only metal1 showing, every layer back after Show All, and a
plan for where `D`'s via goes.

## Part 3: Route the three nets

How do you get from each pin to the next without touching anything else?

| net | from | to |
|---|---|---|
| `Q` | `dff0/Q` | `and1/A` |
| `n1` | `and1/X` | `and2/A` |
| `n2` | `and2/X` | `buf0/A` |

Each pin is a box on `li1.pin - 67/16`, 0.17 µm on a side, with the pin's name on `li1.label`. You
put an `mcon` on it, surround the `mcon` with a metal1 pad, and join the two pads with metal1.
Start with net `Q`.

1. Show only the layers you route with. In the Layers panel, click `li1.pin - 67/16`, then
   `Ctrl`+click `li1.label`, `mcon.drawing`, `met1.drawing`, `met1.pin` and `met1.label`, and
   choose Show Only Selected from the right-click menu. The last two are for Part 4. Each pin is
   now a small red square with its name on it.

2. Zoom in on `dff0/Q` and `and1/A` with the mouse wheel, until each pin square is about a
   centimetre across on screen.

3. Put the `mcon` on the `Q` pin. Pick `mcon.drawing - 67/44`, press `R`, and point at the pin
   square's lower-left corner: object snap pulls the pointer onto the corner, and the status
   bar's `xy` shows the corner's position. Click, then type the size: Tab, `0.17`, Tab, `0.17`,
   Return.

   ![Zoomed on dff0/Q and and1/A with only the routing layers shown: the Box tool's w: 0.17 and h: 0.17 fields at the top left, the snap marker on the Q pin's lower-left corner, and xy 6.95000 0.42500 in the status bar](../assets/img/ad104k-cap-03-pin-snap.png)

   *The first `mcon` of net `Q`: the click has snapped to the `Q` pin's corner, and the size is
   typed in the `w:` and `h:` fields.*

   The pins' edges sit on a 0.005 µm grid while KLayout's grid is 0.01 µm, but object snap lands
   on the pin's own corner, so the `mcon` covers the pin exactly.

   <details>
   <summary>Check your reading</summary>

   Select your `mcon` and press `Q`: Box Properties gives its corners. These are the pins' boxes
   on `li1.pin`, from each cell's own box with the x the cell was placed at added on
   ([Routing by hand](../guide/routing-by-hand.md) shows how). Your `mcon` should match the first
   row.

   | pin | x | y |
   |---|---|---|
   | `dff0/Q` | 6.950–7.120 | 0.425–0.595 |
   | `and1/A` | 7.505–7.675 | 1.785–1.955 |
   | `and1/X` | 9.345–9.515 | 2.125–2.295 |
   | `and2/A` | 9.805–9.975 | 1.785–1.955 |
   | `and2/X` | 11.645–11.815 | 2.125–2.295 |
   | `buf0/A` | 12.105–12.275 | 1.105–1.275 |
   | `dff0/CLK` | 0.145–0.315 | 1.105–1.275 |
   | `dff0/D` | 1.445–1.615 | 1.105–1.275 |
   | `and1/B` | 8.425–8.595 | 1.445–1.615 |
   | `and2/B` | 10.725–10.895 | 1.445–1.615 |
   | `buf0/X` | 13.015–13.185 | 0.425–0.595, 1.785–1.955 or 2.125–2.295 |

   The last five are for Part 4. `buf0/X` has a pin box at three heights on the same li.

   </details>

4. Put the `mcon` on `and1/A` the same way.

5. Draw the metal1 with `met1.drawing - 68/20` and the Box tool: a pad round each `mcon` and a
   wire joining the pads. To make a shape exact, select it and press `Q`, then set its corners in
   Box Properties. Each shape has to meet these rules:
   - `met1.4`: the pad covers the `mcon` by at least 0.03 µm on every side.
   - `met1.5`: on one axis, the pad extends 0.06 µm past the `mcon` on both sides. A pad
     0.29 µm wide leaves 0.06 µm on each side of a 0.17 µm `mcon` on the x axis.
   - `met1.2`: metal1 stays 0.14 µm from metal1 it is not connected to. The rails occupy
     y ≤ 0.24 and y ≥ 2.48, so your metal1 stays between y = 0.38 and y = 2.34, and clear of
     `dff0`'s straps.

   A click on your shape can select the cell under it instead. Click again at the same spot: each
   click selects the next object under the pointer, and the status line names what is selected.

6. Check the net: `Magic → Run Magic DRC...`, Style `drc(fast)`, Mode Flat. If there are markers,
   open the rule in the browser, look it up in the decoder, fix the shape, and check again.

   ![Net Q routed, with only the routing layers shown: a metal1 pad up from the Q pin's mcon and a metal1 wire across to the mcon on and1/A](../assets/img/ad104k-cap-04-routed.png)

   *Net `Q`, routed: a pad up from the `Q` pin and a wire across to `and1/A`, both on metal1.*

   You should see `No DRC errors in datapath.`

7. Route `n1` and `n2` the same way: two `mcon`s, two pads and a joining wire each, and a
   `drc(fast)` check after each net.

8. Save the block: `File → Save`. The file was opened from disk, so it saves at once, with no
   dialog, and the `[+]` goes from the window title.

9. Run `make layout`. If DRC reports a violation, use its rule name to find out what's wrong,
   fix it in KLayout, save, and run it again.

**You should see** `No DRC errors in datapath.` under `drc(fast)` after all three nets are routed,
and `DRC, default rule set 0` from `make layout`. The full rule set will still report 32, and LVS
will still fail, until you've done Parts 4 and 5.

## Part 4: Bring out the pins

How does your block get pins of its own?

1. Bring out the block's own pins, `CLK`, `D`, `A`, `B` and `Y`. Each one is an `mcon` on a
   cell's li pin with a metal1 pad over it. The circuit at the top tells you which cell each pin
   belongs to: `CLK` and `D` go to the flip-flop, `A` and `B` to the free input of `and1` and
   `and2` (their `B` pins), and `Y` comes from the buffer's output. Find each pin on screen as in
   Part 3. Use the spot you chose in Part 2 for `D`; to see the D pin's li, select
   `li1.drawing` in the Layers panel and choose Show from the right-click menu.

2. A pin's pad stands on its own, so it also has to meet `met1.6`, metal1's minimum area. Draw
   the first pad 0.29 × 0.23 µm, the smallest that meets `met1.4` and `met1.5`, and run DRC with
   `drc(fast)`. The message says
   `Magic counts 3 DRC errors in datapath. The report has 3 error markers, rule met1.6.`, and
   the browser gives the rule:

   ```
   Metal1 minimum area < 0.083um^2 (met1.6)
   ```

   Make the pad big enough (the decoder has the numbers), check again until the message says
   `No DRC errors in datapath.`, and draw the other four pads that size from the start.

3. Name each pin with a text. Pick `met1.label - 68/5`, press `T`, type the name in the Text field
   of the Tool Options panel, and click in the middle of the pad. Do this for `CLK`, `D`, `A`,
   `B` and `Y`, then put `VGND` on the bottom rail and `VPWR` on the top one. The cells' rails
   already join into two strips, so these two texts go straight on them.

4. Save (`File → Save`) and run `make layout`. You should see `ports (none)`.

   A text names a net, while a **port** is a name that the extractor puts on the `.subckt` line.
   Without ports, `make layout` reports `ports (none)`, and the pin table at the end of
   `results/lvs.report` has nothing on your side to pair with the schematic's pins: it pairs
   `CLK` with `(no pin, node is CLK)`, and so on.

5. Ask the tool which texts make no port: `Magic → Check ports`. The message says:

   ```
   In datapath: 7 texts that name nets in Magic but make no ports (CLK, D, A, B, Y, VGND, ...).
   ```

   In the browser, By Cell → `[datapath]` has one P2 item for each of your texts. Each reads like
   this one, with your text's name and its position where the dots are:

   ```
   text 'CLK' at (...) on 68/5 (met1.label) names a net
   in Magic but makes no port, so netgen fails pin matching.
   The form both accept is a text on 68/5 over a box on 68/16.
   ```

   At the browser's normal size the Info pane cuts these lines short; maximise the browser to
   read them whole.

6. Turn the texts into ports: pick `met1.pin - 68/16` and draw a box under each text, the size of
   the pad for the five signal pins (object snap puts the clicks on the pad's corners), and a box
   inside the rail under `VGND` and under `VPWR`. Run `Magic → Check ports` again: the message
   says `No port findings in datapath.`

7. Save again and run `make layout`:

   ```
         ports                  CLK D A B Y VGND VPWR
         DRC, default rule set  0
         DRC, full rule set     32
         LVS                    Netlists do not match

         rules broken:
           All nwells must contain metal-connected N+ taps (nwell.4)
           P-diff distance to N-tap must be < 15.0um (LU.3)
           N-diff distance to P-tap must be < 15.0um (LU.2)
   ```

   Your names may come in another order. The checker builds its timing testbench around the
   order your block has.

**You should see** `ports` listing `CLK`, `D`, `A`, `B`, `Y`, `VGND` and `VPWR`, default DRC at
0, and the full rule set still at 32. LVS still says `Netlists do not match`, but the block's
pins are all there now: the pin table at the end of `results/lvs.report` pairs each pin with
the schematic's and ends `Cell pin lists are equivalent.` The taps you add in Part 5 fix the
rest.

## Part 5: Add the tap cells

What are the 32 violations, and what fixes them?

All 32 violations are about **well taps**. Nothing in your row ties the n-well to VPWR or the
substrate to VGND, because `sky130_fd_sc_hd` cells are drawn without taps on purpose, as you saw
in Lab 01 on the foundry's own inverter.

1. The extracted netlist shows the same fault, although it never uses the word "tap". Extract the
   block: `Magic → Extract with Magic...`, Netlist only, OK. The window with Magic's netlist
   opens at the top; scroll to the end, where the `.subckt datapath` lines are, and find the
   buffer:

   ```spice
   Xbuf0 VGND VPWR Y buf0/A dff0/VPB VSUBS sky130_fd_sc_hd__buf_1
   ```

   The netlist is also in `gds/datapath.magic.spice`, so `grep Xbuf0 gds/datapath.magic.spice`
   finds the same line. The buffer's subcircuit line, further up, gives its pins as
   `VGND VPWR X A VPB VNB`, so the last two are the cell's bodies. `dff0/VPB` and `VSUBS` are
   invented node names, given to bodies that aren't connected to anything.

2. You fix this by placing a cell rather than by drawing a shape: one
   `sky130_fd_sc_hd__tapvpwrvgnd_1`, 0.46 µm wide, at each end of the row. The left one's
   origin, its lower-left corner, goes 0.46 µm left of the row's origin; the right one's goes at
   the row's right-hand end, which you measured in Part 1. Two taps 14.26 µm apart are enough to
   satisfy `LU.2` and `LU.3`, because those rules only ask for a tap within 15 µm.

3. Bring the tap cell into your layout. `File → Import → Other Files Into Current` opens an
   import dialog. Click the `...` button beside Files, pick
   `gds/sky130_fd_sc_hd__tapvpwrvgnd_1.gds`, choose the Import Mode
   `Extra cells - Import as extra cells`, and click Import. The tap cell appears in the Cells
   panel as a second top cell.

   ![KLayout's import dialog: Files holds the path of gds/sky130_fd_sc_hd__tapvpwrvgnd_1.gds, and Import Mode is set to Extra cells - Import as extra cells](../assets/img/ad104k-cap-05-import.png)

   *Extra cells adds the tap cell to the file without placing it anywhere.*

4. Place the taps. Press `I` for the Instance tool. In the Instance tab of the Tool Options
   panel, Library is `Local (no library)`, the cells of your own file; type
   `sky130_fd_sc_hd__tapvpwrvgnd_1` in Cell. Zoom in on the left end of the row, point where the
   tap's origin goes, with the status bar's `xy` showing that spot (it snaps to the 0.01 µm grid),
   and click. Do the same at the row's right-hand end.

   ![The Instance tool: Library Local (no library) and Cell sky130_fd_sc_hd__tapvpwrvgnd_1 in the Tool Options panel, and the tap cell drawn at the pointer at the left end of the row](../assets/img/ad104k-cap-06-instance.png)

   *The tap cell from the Local library, about to be placed at the left end of the row.*

5. Check each tap's position. Select it (click it, and click again if the status line names
   another cell) and press `Q`. Instance Properties shows Position of cell origin; if it isn't
   where step 2 says, type the right x and y there and click Ok.

6. Switch to the full rule set: `Magic → Run Magic DRC...`, Style `drc(full)`, Mode Flat. You
   should see `No DRC errors in datapath.`

   ![The full row with a tap cell at each end, and only the routing layers and the taps' tap layer shown](../assets/img/ad104k-cap-07-taps.png)

   *The row with a tap at each end.*

7. Before you extract again, predict what the body terminals on the `Xbuf0` line will be now.
   Then extract again and find the line. It now reads:

   ```spice
   Xbuf0 VGND VPWR Y buf0/A VPWR VGND sky130_fd_sc_hd__buf_1
   ```

8. Run LVS in the tool: `Magic → LVS with netgen...`. Click Browse..., pick
   `spice/datapath_sch.spice`, and leave Subcircuit at `datapath`, which the dialog picks because
   it has your top cell's name. Click OK.

   ![The LVS result message: datapath matches datapath in datapath_sch.spice, then lvs: datapath against datapath in .../spice/datapath_sch.spice (sky130A): netgen: Circuits match uniquely. The layout matches.](../assets/img/ad104k-cap-08-lvs-match.png)

   *netgen agrees with the schematic you were given.*

   netgen's report opens in a window of its own, scrolled to its end, where it says
   `Final result: Circuits match uniquely.`

9. Save (`File → Save`) and run `make layout`.

**You should see** `No DRC errors in datapath.` under `drc(full)`, `Circuits match uniquely.` from
netgen, and from `make layout` 0 under both rule sets and `match` in LVS.

## Part 6: Time it

How fast can you clock what you built?

1. Run the full check:

   ```bash
   make
   ```

   For the reference block it prints:

   ```
     YOUR BLOCK

         outline                14.64 x 3.20 um   =  46.85 um2
         cells placed           2 x and2_0, 1 x buf_1, 1 x dfxtp_1
         cells in the row       and2_0, buf_1, dfxtp_1, tapvpwrvgnd_1
         ports                  CLK D A B Y VGND VPWR
         DRC, default rule set  0
         DRC, full rule set     0
         LVS                    match

     HOW FAST CAN YOU CLOCK IT

         CLK rise -> Y rise        601.05 ps    (measured on your extracted layout)
         D setup at the flop       103.32 ps    (sky130_fd_sc_hd__tt_025C_1v80.lib)
         shortest legal period     704.37 ps
         f_max                    1419.71 MHz
   ```

   Your routing differs from the reference's, so your delay and `f_max` will differ in the last
   digits.

2. Match the lines to the timing rule:

   $$T_{\text{clk}} \ge t_{\text{clk}\rightarrow Q} + t_{\text{logic}} + t_{\text{setup}}$$

   The first two terms are simulated on your own geometry, with every parasitic capacitance
   Magic could find. The third is looked up in `sky130_fd_sc_hd__tt_025C_1v80.lib`, because setup
   time is a property of the flip-flop's internals and you can't get it from your layout. As
   [What sets the clock frequency](../guide/why-the-clock-cannot-go-faster.md#a-real-path)
   points out, that is the same Liberty file the digital track synthesises against in
   [DD103](https://uoftasic.com/dd103/).

3. Divide your `CLK rise -> Y rise` by the foundry cell's `one stage` delay from Lab 05 (34.48 ps
   on that page), and write down how many inverter delays it is. Why do four gates add up to
   that many?

   <details>
   <summary>Answer</summary>

   With the numbers on these pages, 601 ps is about 17 inverter delays. Most of it is the flip-flop's
   clock-to-Q, and the `and2_0` cells you were given are the weakest AND in the library.
   Swapping in `and2_2` would win back some of that time, at the cost of more area.

   </details>

**You should see** an `f_max` printed. The reference block gives 1419.71 MHz.

## Part 7: The GDS

What do you hand to a foundry, and what is in it?

1. You already have it. `gds/datapath.gds`, the file you saved from KLayout and `make` graded, is
   GDSII, the file a foundry would accept. Run `ls -l gds/datapath.gds`. Magic wrote the starting
   file at 20,988 bytes; the one you saved also holds your routing, texts, pin boxes and the tap
   cell (25,000 bytes in the run this page was written from). Everything before this step, the
   DRC, the LVS and the extracted netlist, was for convincing yourself that the layout is right.

2. In the Cells panel, click the arrow beside `datapath`. The library cells are listed below it as
   separate cells, because GDS is hierarchical: your block places them and draws only its own
   shapes.

   ![KLayout with the finished block: the Cells panel lists datapath with sky130_fd_sc_hd__and2_0, sky130_fd_sc_hd__buf_1, sky130_fd_sc_hd__dfxtp_1 and sky130_fd_sc_hd__tapvpwrvgnd_1 below it](../assets/img/ad104k-cap-09-cells.png)

   *Your block and the four library cells it places.*

3. Magic didn't regenerate the library cells' geometry when it wrote the starting file. It
   copied their bytes from the foundry's own GDS file, which is what the `Copying output for
   cell` lines in `results/place.log` say, and what the `GDS_START` and `GDS_END` properties in
   the PDK's `.mag` files for those cells are for. KLayout read those cells from your file and
   wrote them back out each time you saved.

**You should see** `gds/datapath.gds` with your work in it, and the library cells listed
separately in KLayout's Cells panel.

## Finishing

You're done when `make` on your own routed block reports 0 under both rule sets, `match` in LVS
and an `f_max`.

Questions:

- Why did the default rule set report 0 while the full one found 32 violations?

  <details>
  <summary>Answer</summary>

  All 32 break the three well-tap rules (`nwell.4`, `LU.2`, `LU.3`), and the default rule set
  leaves those rules out; only `drc(full)` checks them
  ([The full DRC rule set](../guide/the-rule-set-you-are-not-running.md)). The cells are drawn
  without taps on purpose, so the row needed tap cells, which you added in Part 5.

  </details>

- Name three reasons a real chip runs at a fraction of your 1.42 GHz.

  <details>
  <summary>Answer</summary>

  Any three of: logic depth (a real critical path is twenty to forty levels, not four), wires
  (delay grows roughly with the square of length, and real nets are hundreds of microns to
  millimetres long), clock skew and jitter, and margin (sign-off is at the slow-slow corner,
  125 °C and low supply, where everything is 30–50 % worse).
  [What sets the clock frequency](../guide/why-the-clock-cannot-go-faster.md#why-a-real-chip-runs-at-200-mhz)
  works through each one.

  </details>

Submit: nothing for this lab.

## Going further (optional)

`make ref` and `make refcheck` build and check the reference block. `tcl/route_ref.tcl` routes it
with a comment on every coordinate; the package's
[`solutions/README.md`](https://github.com/uoftasic/ad104-k/tree/main/labs/capstone-place-and-route/solutions)
discusses five of the decisions in it. They're worth reading once your own block passes.

You have now done by hand, for four cells, what [DD103](https://uoftasic.com/dd103/) does with
LibreLane for a whole design in about a minute: place cells in rows, insert taps, route, check
DRC, check LVS, and write GDS. The tool repeats the same steps a hundred thousand times, guided
by a cost function, and it never forgets the taps.

Next on the Course path: this is the last lab in AD104. The home page lists the
[next courses](../index.md#next-courses).
