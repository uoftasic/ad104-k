# KLayout cheat sheet

This page lists what you do in KLayout in this course: the command line, the keys, the menus and
their dialogs, the Magic menu, the traps, and the `make` targets.
[Drawing in KLayout](../guide/drawing-in-klayout.md) explains them.

## Starting

```bash
cd labs/lab-03-draw-an-inverter            # the lab's folder
klayout -e -n sky130A gds/my_inv.gds &     # edit the file, with the SKY130 technology
klayout -n sky130A FILE.gds &              # view only, with no drawing tools (Lab 01's library)
```

`-e` opens KLayout as an editor. `-n sky130A` applies the technology to the file named, which
gives the layers their names and colours. Wait until the file name shows in the title bar. A new
workbench asks the `Tip` question about the cell hierarchy once; click `Yes`. Double-click the
title bar to maximise the window. Open one file per KLayout.

## Keys

The ones the labs use. Each key's menu item is beside it.

| Key | Does | Menu |
|---|---|---|
| `F` | fit the cell in the window | `Display → Zoom Fit` |
| `Z` / `Shift+Z` | zoom in / out | `Display → Zoom In` / `Zoom Out` |
| mouse wheel | zoom about the pointer | |
| `Shift+F` | draw every level of the hierarchy | `Display → Full Hierarchy` |
| `Ctrl+F` | draw the top cell only, subcells as frames | `Display → Top Level Only` |
| `E` / `Ctrl+E` | look inside the selected instance / go back up | `Display → Descend Into` / `Ascend` |
| `R` | the Box tool | `Edit → Mode → Box` |
| `T` | the Text tool | `Edit → Mode → Text` |
| `P` | the Path tool | `Edit → Mode → Path` |
| `I` | the Instance tool | `Edit → Mode → Instance` |
| `S` | the Partial tool: stretch an edge | `Edit → Mode → Partial` |
| `K` / `Shift+K` | the ruler / clear all rulers | `Edit → Mode → Ruler+` / `Edit → Clear All Rulers And Annotations` |
| `M` | Move Quickly: move the selection with the mouse | `Edit → Mode → Move Quickly` |
| Tab, then a number | after a Box tool's first click: type the width in `w:`, Tab, the height in `h:`, Return | |
| `Q` | properties of the selection: corners, size, layer, position | `Edit → Properties` |
| `Del` | delete the selection | `Edit → Delete` |
| `U` / `Shift+U` | undo / redo | `Edit → Undo` / `Edit → Redo` |
| `Ctrl+C`, `Ctrl+V` | copy, paste | `Edit → Copy`, `Edit → Paste` |
| `Ctrl+A` / `Ctrl+D` | select all / unselect all | `Edit → Select → Select All` / `Unselect All` |
| Escape | cancel what the tool is doing, and go back to `Select` | |
| `G` / `Shift+G` | finer / coarser grid | `View → Grid` |
| `F3` | show or hide the Tool Options panel | `View → Tool Options` |

Not to use: `Ctrl+S` (fails, see Traps), `Ctrl+O` (opens `Open Hierarchical Layout...`),
`Ctrl+N` (`New Hierarchical Layout...`). The keys `0` to `6`, `8` and `9` change which layers
are shown (`Edit → Layer Navigation`); the labs don't use them.

## Menus

The items the labs use. The menu bar reads `File`, `Edit`, `View`, `Bookmarks`, `Display`,
`Tools`, `Macros`, `Magic`, `Help`, `Efabless sky130`.

| Menu item | Does |
|---|---|
| `File → Save` | saves the file; a file opened from disk saves with no dialog |
| `File → Save As` | saves under a new name; `Save Layout Options` then asks for `OK` |
| `File → New Layout` | a new, empty layout: set `Technology` to `sky130A - SkyWater 130nm technology` and `Top cell` to the cell's name (Lab 04) |
| `File → Import → Other Files Into Current` | brings another file's cells into this one; with `Extra cells - Import as extra cells` they are added without being placed (capstone) |
| `File → Layout Properties` | the layout's `Technology`; set it to sky130A when the layers show as numbers |
| `File → Exit` | closes KLayout (`Ctrl+Q`) |
| `View → Grid` | `10 nm` (ticked) or `5 nm (default)`, and the finer and coarser grid |
| `Display → Full Hierarchy`, `Top Level Only`, `Descend Into`, `Ascend` | see Keys |
| `Edit → Properties` | `Q` |

In the Layers panel, right-click for: `Show Only Selected`, `Show All`, `Hide`, `Show`,
`Hide Empty Layers` (ticked, so only layers with shapes are listed).

### The Magic menu

The klayout-magic-pcells plugin adds this menu between `Macros` and `Help`.

| Entry | Dialog | Result |
|---|---|---|
| `Run Magic DRC...` | `Style` (`drc(fast)`, `drc(full)`, `drc(routing)`), `Mode` (`Hierarchical: every cell, then the top cell` or `Flat: Magic's verdict on the flattened mask`), `Area` (`Whole cell`, or a part of it). It opens on `drc(full)`, `Flat`, `Whole cell`, and keeps your last choice | message `Magic: Magic DRC`, then the Marker Database Browser |
| `Check the visible area with Magic DRC` | none; reruns the last style and mode on the area on screen | message, browser |
| `Extract with Magic...` | `Cell`, and `Netlist only` or `With parasitic capacitance` | message, the netlist window, and `<cell>.magic.spice` (or `<cell>.magic.pex.spice`) in the GDS file's folder |
| `LVS with netgen...` | `Schematic` (a path, or `Browse...`) and `Subcircuit` | message, browser, and netgen's report window, which opens at its end |
| `Check generated layers` | none | message, browser with items `F1` to `F5` |
| `Check ports` | none | message, browser with items such as `P2` |
| `Rule differences` | none | a window comparing Magic's rules with KLayout's decks; `Close` at its bottom right |
| `Settings...` | none | a window listing the plugin's settings and where each comes from; `Close` |

Every entry checks the layout as it is in KLayout, saved or not. Return presses `OK` in the
plugin's dialogs and message boxes.

| Rule set in `make`'s output | Style in the dialog |
|---|---|
| default | `drc(fast)` |
| full | `drc(full)` |

### Result messages

| Window | Read |
|---|---|
| DRC message | the first line, such as `18 DRC error markers in drc_03, 2 rules: licon.8 10, licon.8a 8.` or `No DRC errors in inv_ref.`; Magic's own count, the number `make` prints, is `Magic's drc list count total N` further down |
| Check generated layers message | the first line, such as `In my_inv: 1 transistor that Magic reads as another device or none; 2 shapes or cuts that Magic drops (licon1.drawing).`; on a finished cell `F1 0, F2 0, F3 0, F4 0` |
| Check ports message | `In my_inv: 1 text that names a net in Magic but makes no pin (A).`; on a finished cell every `P` count is 0 |
| LVS message | `inv_ref matches my_inv in my_inv_sch.spice.`, or `... does not match ...` with what the report marks |
| Extract message | `Magic extracted inv_ref (netlist only).` and the netlist's path |

### The Marker Database Browser

| Part | Use |
|---|---|
| `Directory`, `By Category` | open it, then the check's category (`Magic DRC`, `netgen`, `F1`…, `P2`…), then a rule or item |
| `Markers` | click one and the view zooms to it on the layout |
| `Info` | the item's text: for DRC, Magic's message, the rule sets that have the rule and the line of Magic's tech file |
| counts | `8 (7)`: 8 items, 7 not yet looked at; `- 1` or `all waived`: information only (`Export`, `Magic said`) |
| the green arrow, top left | reruns the same check and replaces the report |
| double-click the title bar | maximise; then drag the divider between `Directory` and `Markers` to the left to read a long item whole |
| `Close` | closes it; do this before you use the `Magic` menu again |

### Windows you may meet

| Window | When | What to do |
|---|---|---|
| `Magic: Magic DRC` with a progress bar and `Cancel` | a check that runs longer than a moment | wait, or `Cancel`, which answers `Magic DRC was cancelled; Magic was stopped.` |
| `Magic DRC is still running in this view. Cancel it and start ...?` | you start a second check while one runs | `No` to let the first one finish |
| `Which PDK?` | the plugin can't tell the process, which happened only with `KMP_PDKS` unset | choose `sky130A`, `OK` |
| `Load Layer Properties File` | after you set a layout's technology in `File → Layout Properties` | `Yes` |
| `Save Needed` | `File → Exit` with unsaved changes; it has no Save button | `Cancel`, then `File → Save` |

## Traps

1. **`Ctrl+S` doesn't save.** It shows `Save Hierarchical Layout failed` and
   `The library map file could not be read`. Use `File → Save`.
2. **`File → Open` gives the file no technology** when KLayout was started from a terminal, and
   replaces the file you had open. Start KLayout with the file's name instead.
3. **Two files in one KLayout** crashed it with `Application Crashed` when a typed box was
   finished.
4. **The Marker Database Browser stays in front**, over the `Magic` menu. Close it first.
5. **Return in the browser** opens its `Configuration` dialog; click `Cancel`.
6. **After `Browse...` in the LVS dialog**, Return opens the file dialog again. Click `OK`.
7. **Undo includes layer visibility**, so `U` after `Show Only Selected` may undo that instead of
   your edit.
8. **Subcells and the plugin's devices draw as empty frames** until `Shift+F`.
9. **A new layout's Layers panel is empty** until you untick `Hide Empty Layers`.
10. **The Box tool stays on** after a box; Escape goes back to `Select`.
11. **LVS with netgen... on a layout holding `sky130_magic` devices** stops with
    `lvs: netgen failed` in plugin v0.6.2.

## netgen in a terminal

From the lab's folder, on the netlist that `Extract with Magic...` wrote beside the layout:

```bash
netgen -batch lvs "gds/my_and2.magic.spice my_nand2" "spice/swapped_sch.spice my_nand2" \
  $PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl
```

The arguments are the layout netlist and its cell, the schematic netlist and its cell, and the
PDK's setup file. netgen writes its report to `comp.out` in that folder. Look for
`Circuits match uniquely.`; anything else, read the report from the bottom up.

## make

| Target | Does |
|---|---|
| `make` | every check on the files you saved, then `PASS` or `FAIL` with a reason |
| `make layout` | Lab 04 and the capstone: the DRC and LVS part only |
| `make gen` | Lab 04: the generated inverter, `gds/my_inv_gen.gds` |
| `make scaffold` | Labs 03 and 04 and the capstone: put the starting files back |
| `make reset` | Lab 02: put the five broken cells back |
| `make cells` | Lab 04: rebuild the two cells the blocks use |
| `make mine`, `make table` | Lab 05: compare your own cell; print the comparison again |
| `make clean` | delete `results/` |

`make` sets `PDK=sky130A` itself and runs Magic and netgen on your saved GDS file, the same
programs the `Magic` menu runs.
