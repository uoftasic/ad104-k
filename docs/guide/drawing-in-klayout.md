# Drawing in KLayout

KLayout is a polygon editor. You pick a layer in the Layers panel, pick a tool, and draw the
shape. What you draw is exactly what goes into the GDS file: KLayout adds nothing, so every mask
layer of a transistor, implants and cuts included, is a box you draw yourself.

This page explains the parts of KLayout the labs use. You fix your first shapes in
[Lab 02](../labs/lab-02-break-it-on-purpose-overview.md) and draw your first cell in
[Lab 03](../labs/lab-03-draw-an-inverter-overview.md). The
[KLayout cheat sheet](../reference/klayout-cheatsheet.md) lists every key and menu item the course
uses on one page. [Getting started](getting-started.md#the-klayout-window) names the parts of the
window.

## Layers

The Layers panel on the right lists the layers, one row each, as
`diff.drawing - 65/20 - 65/20`: the layer's name (`diff`), its purpose (`drawing`), and its GDS
layer and datatype (65/20), which the panel shows twice. The pages write each layer once, as
`diff.drawing - 65/20`. The course uses three purposes:

| Purpose | What a shape on it is | Example |
|---|---|---|
| `.drawing` | a mask shape | `li1.drawing - 67/20` |
| `.label` | a text, which names a net | `li1.label - 67/5` |
| `.pin` | a pin box, which makes a named net a port of the cell | `li1.pin - 67/16` |

The panel starts narrow and cuts the names short. Drag its left edge to the left until they
fit.

- **Click a row** to make that layer the one you draw on.
- **Right-click a row** for the layer menu. `Show Only Selected` hides every layer but the
  selected one, which is the quickest way to see one layer on its own; `Show All` brings the rest
  back.
- **Hide Empty Layers** is ticked in that menu, so the panel lists only layers that have shapes.
  In a new layout the panel is empty, and a layer you haven't drawn on yet isn't listed. Untick
  `Hide Empty Layers` to see every layer, as Lab 03 has you do before its first new layer.

## Moving round

| Key | Does |
|---|---|
| `F` | fit the whole cell in the window (`Display → Zoom Fit`) |
| `Z` / `Shift+Z` | zoom in / out (`Display → Zoom In`, `Zoom Out`) |
| mouse wheel | zoom in and out about the pointer |
| `Shift+F` | draw every level of the hierarchy (`Display → Full Hierarchy`) |
| `Ctrl+F` | draw only the top cell, with its subcells as named frames (`Display → Top Level Only`) |

The status bar along the bottom gives the pointer's position in µm after `xy`. Rest the pointer
on a shape and the status bar names it and its layer, with its corners in nanometres:
`box(0,3000 4000,6000) on nwell.drawing - 64/20 - 64/20 in my_nand2@1` is a box from (0, 3.00)
to (4.00, 6.00) µm.

The grid is 10 nm (`View → Grid` shows `10 nm` ticked), and clicks snap to it. In the Tool
Options panel on the left, `Snap to other objects` is ticked too, so a click near the corner or
edge of a shape already on screen lands on it. That is how you start a box exactly on the corner
of the shape next to it.

## Drawing a box

Every shape in this course is a box. To draw one:

1. Click its layer in the Layers panel.
2. Press `R` (or click `Box` in the toolbar), with the pointer over the drawing.
3. Click the box's lower-left corner.
4. Either click the opposite corner, or press Tab, type the width in the `w:` field that
   appears at the top left of the drawing, press Tab, type the height in `h:`, and press Return.

The typed form is how you draw an exact size, such as a 0.17 × 0.17 µm contact cut:

![The Box tool with a width and height typed, before Return.](../assets/img/ad104k-l02-09-box-typed.png){fig-alt="The top-left part of KLayout's drawing with the Box tool active: two fields reading w: 0.17 and h: 0.17 above the layout, and the crosshair at the corner where the box starts."}

*The `w:` and `h:` fields of the Box tool, from Lab 02. Return draws the box.*

The Box tool stays on after a box, so the next click starts another one. Press Escape, which
goes back to `Select`, before you click on shapes again. The toolbar also has `Path` (`P`) and
`Polygon`; the labs draw only boxes.

## Changing a shape

Click `Select` in the toolbar, then click a shape to select it. Dragging a rectangle in an empty
part of the drawing selects every shape that lies entirely inside it.

| Key | Does |
|---|---|
| `Q` | opens `Object Properties` for the selection (`Edit → Properties`) |
| `Del` | deletes the selection |
| `U` / `Shift+U` | undo / redo (`Edit → Undo`, `Edit → Redo`) |
| `S` | the Partial tool: click an edge of a shape, move the pointer, and click again to stretch the shape |
| `K` / `Shift+K` | the ruler: click two points and the status bar gives the distance; `Shift+K` clears the rulers |
| `Ctrl+C`, `Ctrl+V` | copy and paste the selection |

`Q` is how you read or set a shape's size exactly. For a box, `Object Properties` shows
`Box Properties`: the cell, the layer, and on the `Corners` tab the lower-left and upper-right
corners, the centre and `Width/height`. Type new corners and click `Ok` to change the box.
Lab 01 reads a contact's size this way, and Lab 02 fixes shapes by editing their corners.

Undo also undoes changes to which layers are shown, so after `Show Only Selected` or `Show All`
an undo may take back the visibility change rather than your edit.

## Texts and pin boxes

**A text names a net; a pin box makes it a port.** netgen takes a cell's ports from Magic's
extraction, and Magic makes a port from a text only when the text sits on a pin box of the
matching layer. A text alone names the net, so LVS can find it, but the cell's port list
stays empty and netgen reports `Top level cell failed pin matching`.

For a pin on li1, such as an inverter's `A`:

1. **The text.** Click `li1.label - 67/5` in the Layers panel and press `T` (or click `Text`).
   In the Tool Options panel, the `Text` tab has a `Text` field: type the name there and press
   Return (until you do, the text under the pointer shows the previous name). Then click on the
   li shape the name belongs to.
2. **The pin box.** Click `li1.pin - 67/16` and draw a box with the Box tool under the text, the
   size of the li shape it labels. Object snap puts your first click on the shape's corner.

![The Text tool placing A on the inverter's A patch.](../assets/img/ad104k-l03-06-text.png){fig-alt="The left part of KLayout with the Text tool active: the Tool Options panel's Text tab with A in the Text field, and the text A in its frame under the pointer over a small li1 patch."}

*The Text tool in Lab 03, with `A` in the `Text` field.*

The supply pins of the course's cells are on metal1, so their texts go on `met1.label - 68/5`
and their pin boxes on `met1.pin - 68/16`. Draw pin boxes with the Box tool, as above; the labs
don't use the toolbar's `Pin` button.

`Magic → Check ports` checks this for you. On Lab 03's inverter with a text `A` and no pin box
under it, its message starts `In my_inv: 1 text that names a net in Magic but makes no pin (A).`,
and its item in the Marker Database Browser says that the text "names a net in Magic but makes
no port, so netgen fails pin matching. The form both accept is a text on 67/5 over a box on
67/16." Check ports is meant for cells you draw. On layouts built from other cells it reports
items that LVS doesn't care about: a pin box with no text in the foundry's `and2_0` (the
capstone), and texts inside the plugin's devices (Lab 04's generated inverter).

## The layers of a hand-drawn cell {#the-layers-of-a-hand-drawn-cell}

Magic generates the implants, and the cut and the li of a contact, when it writes GDS, so in
Magic you paint a diffusion or a contact and get the rest with it. KLayout draws only what you
draw, so you draw each of those layers as a box of its own. These are the layers of Lab 03's
inverter:

| Layer in the Layers panel | What it is | What it must do |
|---|---|---|
| `nwell.drawing - 64/20` | the n-well the PMOS sits in | enclose the p-diffusion by 0.18 µm (`diff/tap.8`) |
| `diff.drawing - 65/20` | source and drain silicon | its height where the poly crosses is W |
| `tap.drawing - 65/44` | well and substrate taps | Lab 03's frame has them already |
| `nsdm.drawing - 93/44` | the n+ implant | cover an n-diffusion by 0.125 µm on every side (`n/psdm.5a`), and an n-tap by 0.125 µm (`n/psdm.5b`) |
| `psdm.drawing - 94/20` | the p+ implant | the same for a p-diffusion or a p-tap |
| `poly.drawing - 66/20` | the gate | its width where it crosses the diffusion is L; run 0.13 µm past the diffusion (`poly.8`) |
| `hvtp.drawing - 78/44` | the high-Vt implant | cover the PMOS gate by 0.18 µm (`hvtp.3`) |
| `licon1.drawing - 66/44` | a contact cut from diffusion or poly up to li | exactly 0.17 × 0.17 µm (`licon.1`) |
| `npc.drawing - 95/20` | the nitride cut a poly contact needs | cover the poly contact's cut by 0.10 µm (`licon.15`) |
| `li1.drawing - 67/20` | local interconnect | cover every cut; 0.08 µm past it on both sides of one axis (`li.5`) |
| `mcon.drawing - 67/44` | a cut from li up to metal1 | exactly 0.17 × 0.17 µm |
| `met1.drawing - 68/20` | metal1, the rails | |
| `li1.label`, `met1.label` | texts | see above |
| `li1.pin`, `met1.pin` | pin boxes | see above |

Magic makes a contact from a `licon1` cut only where li is drawn over it, and on diffusion only
where the diffusion has an implant. A cut that misses either is dropped: it isn't a contact at
all, and the wire it was meant to join stays unconnected.

Magic's DRC has no rule for how far an implant, `npc` or `hvtp` reaches. When Magic reads a GDS
file it works the implants and `npc` out again for itself, and it uses `hvtp` only to decide
which kind of PMOS a gate is. A short implant passes
`Run Magic DRC...`, and a missing `nsdm` shows up there only indirectly: Magic reads the NMOS as
a PMOS and reports well errors round it. `Magic → Check generated layers` is the check for these
layers: it compares what you drew with what Magic would draw for the same transistors, and sorts
what it finds:

| Item | Means |
|---|---|
| `F1` | a layer you drew stops short of where Magic would draw it; the item gives the box to cover |
| `F2` | Magic reads a transistor as another device, or as none |
| `F3` | Magic drops a shape or a cut you drew |
| `F4` | Magic adds conductor you didn't draw |
| `F5` | information only |

On a finished cell F1 to F4 must all be 0. An `nsdm` box drawn flush with the n-diffusion, for
example, gives an F1 item that reads like this (positions left out): "nsdm around the
n-diffusion at (…) stops short. Magic draws nsdm over (…) here, 0.125 um past the n-diffusion;
your nsdm leaves 0.7750 um2 of that uncovered. The rule is n/psdm.5a". A missing `hvtp` gives no
item at all, because a PMOS without it is still a legal device: LVS finds it instead
([Extraction](extraction-is-reverse-engineering.md#pmos-flavours)).

## Saving

Save with `File → Save`. It has no shortcut. A file you opened from disk saves at once, with no
dialog, and the `[+]` in front of its name in the title bar, which marks unsaved changes, goes.

- **Don't press `Ctrl+S`.** In this image it is bound to `Save Hierarchical Layout`, which fails
  with `The library map file could not be read` and saves nothing. `Ctrl+O` belongs to the
  same plugin (`Open Hierarchical Layout...`), so don't use it either. To open another file,
  start KLayout on it ([Getting started](getting-started.md#starting-klayout)).
- **A new layout** (`File → New Layout`, Lab 04) has no file yet. The first time, use
  `File → Save As`, type the file name, and click `OK` in `Save Layout Options`. After that
  `File → Save` works as above.
- **`File → Exit` with unsaved changes** opens `Save Needed`, which offers only
  `Exit Without Saving` and `Cancel`. Click `Cancel`, then `File → Save`.

The Magic menu checks the layout as it is in KLayout, saved or not. `make` reads the file on
disk, so save before every `make`.

## Instances and PCells

An instance is a placement of another cell; [Instances and hierarchy](cells-are-lego.md)
explains why you use them. A layout with instances opens with its subcells drawn as named frames.
Press `Shift+F` to draw them in full.

To place one, press `I` (or click `Instance`). The Tool Options panel then shows the `Instance`
tab: `Library` says where the cell comes from, `Local (no library)` for a cell in your own file,
and `Cell` names it; the magnifier beside `Cell` opens a list to pick from. Click in the drawing
to place it. To move an instance to an exact spot, select it and press `Q`: `Object Properties`
then shows the instance's position.

**PCells** are cells that a program draws from parameters. The `sky130_magic` library, which the
klayout-magic-pcells plugin adds, has the SKY130 devices, and Magic's own device generators draw
them, so a transistor from it is the transistor Magic's device dialog would make. You pick
`sky130_magic` in `Library`, the device in `Cell`, and set its parameters on the `PCell` tab
(`Finger width`, `Length`, `Fingers`, the gate contacts and the guard ring). If you type a value
Magic's generator can't draw, the field shows the value Magic would use, with a warning sign
whose tooltip gives Magic's reason. A placed device draws as an empty frame with its name and
parameters until you press `Shift+F`.
[Lab 04, Part 7](../labs/lab-04-buffer-and-and-overview.md) places two of them.

Plugin v0.6.2 has a known problem here: on a layout that holds devices from `sky130_magic`,
`Magic → LVS with netgen...` stops with a message that starts `lvs: netgen failed`. Lab 04 says
how its generated inverter is checked.

## Traps

Each of these happens in the workbench image:

1. **`Ctrl+S` doesn't save** (see [Saving](#saving)), and `Ctrl+O` opens the wrong dialog.
2. **`File → Open` gives a file no technology** in a KLayout started the way the labs start it,
   with `klayout -e -n sky130A` and a file name. The file replaces the one you had open, and its layers show as bare numbers (`64/20`) instead of
   names. Start KLayout from the terminal with the file's name instead
   ([Getting started](getting-started.md#starting-klayout)).
3. **Two layouts in one KLayout crash it.** With two files open as tabs, finishing a typed box
   with Return closed KLayout with `Application Crashed`. Open one file per KLayout.
4. **The Marker Database Browser stays in front** after a check, over the Magic menu. Click its
   `Close` button, or drag it aside by its title bar, before you use the menu again.
5. **Return in the Marker Database Browser** opens its `Configuration` dialog. Click `Cancel`
   there.
6. **Undo includes layer visibility** (see [Changing a shape](#changing-a-shape)).
7. **A new layout's Layers panel is empty** until you untick `Hide Empty Layers`.
8. **Subcells and PCells show as empty frames** until you press `Shift+F`.
9. **The Box tool stays on** after you draw a box, so the next click starts another one. Press
   Escape to go back to `Select`.
