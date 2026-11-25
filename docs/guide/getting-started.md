# Getting started

Before you start Lab 01 you need three things: the workbench, this course's files inside it, and
KLayout opening with the SKY130 technology and the `Magic` menu. The third is the one that
usually goes wrong, and when it does, nothing tells you why. This page explains how the pieces
fit together. You won't set anything up here: IC101 sets up the workbench, and
[Lab 01, Part 1](../labs/lab-01-open-the-cell-overview.md#part-1-load-the-course) loads this course
into it.

## Prerequisites

[IC101](https://uoftasic.com/ic101/) → [AD101](https://uoftasic.com/ad101/) →
[AD102](https://uoftasic.com/ad102/) → [AD103](https://uoftasic.com/ad103/).

Of the four, AD103 matters most. You should have drawn a CMOS inverter in XSchem and
swept its transfer curve, and you should be comfortable with the idea that $W$ and $L$ are numbers
you choose. AD104 takes that same inverter and asks where the silicon goes.

## The workbench

Everything in this course runs in the noVNC desktop from IC101, which is the image
`hpretl/iic-osic-tools:2026.08`. You start it the way IC101 showed you, open `http://localhost`
in a browser, and type commands in the terminal on that desktop.

The image can work with more than one manufacturing process, and the environment variable `$PDK`
chooses which one. This course needs **`sky130A`**, but the image ships with `PDK=ihp-sg13g2`, a
real 130 nm process from a different foundry, with its own layer names and its own rules.

The course environment script, `/foss/designs/common/.designinit`, switches the whole shell to
SKY130, sets KLayout up with the course's plugin, and defines `mod`, the command that copies a
course's files into your workspace. The change lasts only as long as that shell, but each new
terminal on the workbench desktop loads the script by itself, and running it again does no harm.
If your workspace from IC101 isn't set up, there is no `.designinit` to load, and neither SKY130
nor the plugin is there.

The desktop is 1280 × 800 by default, which fits a laptop's browser, and the labs were checked
at that size. If your browser window has room for more, start the workbench with a larger
desktop. On your laptop, in your `workspace` folder from IC101, run
`VNC_RESOLUTION=1680x1050 ./scripts/start_vnc.sh` on macOS or Linux, or
`set VNC_RESOLUTION=1680x1050` and then `scripts\start_vnc.bat` in the same Command Prompt on
Windows. That starts a new desktop, so save your work first; your files in `/foss/designs` stay,
and only the desktop's size changes. The screenshots in these pages were taken at 1280 × 800.

## KLayout and the Magic menu

You draw in **KLayout**, an open-source layout editor that reads and writes GDS, the file format
foundries take. You check what you draw with **Magic** and **netgen**, the tools the open SKY130
flow is built around: Magic for design rules and extraction, netgen for layout versus schematic.
You don't open Magic yourself. The workspace adds a KLayout plugin, klayout-magic-pcells, which
puts a `Magic` menu in KLayout's menu bar. Each entry in it exports the layout you have open, as
it is in KLayout, runs Magic or netgen on that copy in the background, and shows you what they
found.

The plugin lives in your workspace, in `/foss/designs/klayout/salt/klayout-magic-pcells`, and
`/foss/designs/klayout/PLUGIN_VERSION` names its release, `v0.6.2`. `.designinit` adds
`/foss/designs/klayout` to `KLAYOUT_PATH`, the list of folders where KLayout looks for
technologies and packages, so KLayout loads the plugin when it starts.
The plugin also adds the `sky130_magic` library of transistors, which Lab 04 uses.

### Starting KLayout {#starting-klayout}

You start KLayout yourself, from a terminal on the desktop, in the lab's folder, and give it the
file to open. From the course folder, `/foss/designs/modules/ad104-k`, where `mod ad104-k` puts
you:

```bash
cd labs/lab-03-draw-an-inverter
klayout -e -n sky130A gds/my_inv.gds &
```

`-e` opens KLayout as an editor, with its drawing tools. `-n sky130A` applies the SKY130
technology to the file, which gives the layers their names and colours. The `&` gives you the
terminal back while KLayout stays open.

Wait until the file name shows in the window's title bar; in our runs that took 5 to 10 seconds.
The first time in a new workbench, a `Tip` window asks about showing the full cell hierarchy:
click `Yes`. Then maximise the window by double-clicking its title bar.

Two habits save you trouble later:

- **Start KLayout with the file's name** rather than opening the file from `File → Open`. A file
  opened from the menu replaces the one you had open and gets no technology, so its layers show
  as bare numbers such as `64/20`.
- **Open one file per KLayout.** With two files open as tabs, drawing a box made KLayout crash.
  To work on another file, close KLayout and start it again on that file.

### The KLayout window {#the-klayout-window}

![KLayout with Lab 03's reference inverter.](../assets/img/ad104k-g-klayout-window.png){fig-alt="KLayout filling the screen. The title bar reads KLayout 0.30.11 - inv_ref.gds [inv_ref]. The menu bar reads File, Edit, View, Bookmarks, Display, Tools, Macros, Magic, Help, Efabless sky130. Under it a toolbar with Back, Forward, Select (pressed), Move, Ruler+, Add, Polygon, Box, Text, Path, Instance, Partial, Align, Move Quickly, Pin and sky130A. On the left, the Cells panel with inv_ref, the Libraries panel and the Tool Options panel. In the middle, an inverter drawn in coloured boxes on a black background, with VPWR at the top and VGND at the bottom. On the right, the Layers panel widened to show nwell.drawing - 64/20 - 64/20 down to met1.label - 68/5 - 68/5. The status bar at the bottom reads T sky130A at the left and xy with two numbers at the right."}

*KLayout with Lab 03's reference inverter, `solutions/inv_ref.gds`, and the Layers panel widened
so its names show whole.*

| Part | What it's for |
|---|---|
| the title bar | the file and, in brackets, the cell shown; a `[+]` before the file name means unsaved changes |
| the menu bar | `File` to `Efabless sky130`; the `Magic` menu, between `Macros` and `Help`, comes from the plugin |
| the toolbar | the editing tools: `Select`, `Box`, `Text`, `Instance` and the others |
| `Cells` | the cells in the file; the top one is the one shown |
| `Libraries` | cell libraries, among them the plugin's `sky130_magic` |
| `Tool Options` | the settings of the tool you're using, such as the text of the Text tool |
| the drawing, in the middle | the layout |
| `Layers` | one row per layer; click a row to draw on that layer |
| the status bar | the technology after `T` (it must say `sky130A`), and the pointer's position in µm after `xy` |

[Drawing in KLayout](drawing-in-klayout.md) explains how to use each of them.

### The Magic menu

![The Magic menu open.](../assets/img/ad104k-g-magic-menu.png){fig-alt="The top-left part of KLayout with the Magic menu open under its name in the menu bar. Its entries are Run Magic DRC..., Check the visible area with Magic DRC, then Extract with Magic... and LVS with netgen..., then Check generated layers and Check ports, then Rule differences and Settings..., with a line between each pair."}

| Entry | What it does | First used in |
|---|---|---|
| `Run Magic DRC...` | Magic's design rule check, with a choice of rule set | Lab 01 |
| `Check the visible area with Magic DRC` | the same check on the part of the layout on screen, with the last rule set you chose | not used |
| `Extract with Magic...` | Magic's extraction: the circuit your shapes make, as a netlist | Lab 01 |
| `LVS with netgen...` | netgen's comparison of that netlist with a schematic | Lab 01 |
| `Check generated layers` | the implants, `npc` and `hvtp` you drew, against what Magic would draw, and contact cuts that Magic would drop | Lab 03 |
| `Check ports` | texts that name a net but make no port | Lab 03 |
| `Rule differences`, `Settings...` | the plugin's reference tables | not used |

Each check ends with a message box titled `Magic: ` and the check's name. Its first line gives
the result in plain words, such as `No DRC errors in inv_ref.`, and the lines after it give
details. Behind the message, the Marker Database Browser opens with what the check found, and
extraction adds a window with Magic's netlist, and LVS adds one with netgen's report.

The browser stays in front of the main window, over the `Magic` menu. Click its `Close` button
when you're done with it, or drag it aside by its title bar.

`make` runs the same Magic and netgen on the file you saved, so on a saved layout a check in
KLayout and `make` give the same verdict.

## What the labs give you

Every lab is a folder with a `Makefile`. You do the work in KLayout, and `make` checks it: typing
`make` on its own runs every check in batch, on the files you saved, and prints the result.

| | |
|---|---|
| `make` | run every check and print `PASS` or `FAIL` with a reason |
| `make scaffold` (Lab 03, Lab 04, the capstone), `make reset` (Lab 02) | put the starting files back, so you can start over |
| `make clean` | delete `results/`, the folder where `make` writes its reports |

A lab that needs another target, such as Lab 04's `make layout`, says so in its writeup.

The Makefiles set `PDK=sky130A` themselves and find the plugin in your workspace, so **`make`
checks your layout even in a terminal where `.designinit` didn't run**. Lab 01's `make` also
checks KLayout as that terminal starts it, and if `.designinit` didn't run there, it says so in
plain words.

## Getting help

Ask in the [team Discord](https://discord.gg/hrJnP5UsGz). Layout is a craft, and it's quicker to
have someone show you than to read about it. A screenshot of KLayout with the Marker Database
Browser open on the problem is usually enough for someone to spot it.

When a tool reports a problem, paste its exact words. The Marker Database Browser names a rule
and netgen names a net, and those names are specific enough that someone helping you can search
for them, which they can't do with "it doesn't work".

## Problems starting KLayout

Setup problems with `.designinit` and `mod` are covered at the step where they happen, in
[Lab 01, Part 1](../labs/lab-01-open-the-cell-overview.md#part-1-load-the-course).

| What you see | What it means |
|---|---|
| No `Magic` menu between `Macros` and `Help` | `.designinit` didn't run in the terminal you started KLayout from. Close KLayout, run `. /foss/designs/common/.designinit` in that terminal, and start KLayout again. If the menu is still missing, `KMP_MENU=0` is set, which turns the menu off: run `unset KMP_MENU` and start KLayout again. |
| The layers show as numbers such as `64/20`, and nothing follows `T` in the status bar | The file has no technology: you opened it with `File → Open`, or left out `-n sky130A`. Close KLayout and start it from the terminal as in [Starting KLayout](#starting-klayout). To fix the open layout instead, choose `File → Layout Properties`, set `Technology` to `sky130A - SkyWater 130nm technology`, click `OK`, and click `Yes` when KLayout asks to load the new layer properties file. |
| KLayout closes with `Application Crashed` | Two files were open in one KLayout. Start KLayout again with one file. |
| `Save Hierarchical Layout failed` and `The library map file could not be read` | You pressed `Ctrl+S`, which in this image belongs to a plugin for cell libraries. Save with `File → Save`. |
| `Save Needed` when you close KLayout, with only `Exit Without Saving` and `Cancel` | You have unsaved changes. Click `Cancel`, then `File → Save`, then close KLayout. |
| The Marker Database Browser covers the `Magic` menu | It stays in front after every check. Click its `Close` button, or drag it aside by its title bar. |
| The Layers panel is empty | It hides layers with no shapes, and a new layout has none. Right-click in the panel and untick `Hide Empty Layers`. |
| Cells, or the transistors from `sky130_magic`, show as empty frames with a name in them | KLayout draws only the top level of the hierarchy until you press `Shift+F`. |
| A `Which PDK?` window when you run a check | The plugin can't tell which process the layout is for. `.designinit` tells it with `KMP_PDKS=sky130A`; in our runs the window appeared only with that variable unset. Choose `sky130A` and click `OK`. |
