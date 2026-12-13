# KLayout screenshot rigs

Two rigs drive KLayout's Qt GUI in a throwaway container with xdotool and write
PNGs. Both run the same step language (`rig.sh`, below) and use the same
workspace folder.

- **The XFCE rig** takes AD104-K's screenshots. It runs the workbench's own
  desktop, XFCE with the image's settings, at the students' 1280 × 800, and keeps
  one container up while you drive it one step at a time or with a steps file.
  It comes from the plugin 0.6.1 re-spike (`ad104-split/spike/k061/exp/`), which
  recorded the plugin's window positions and the Magic menu's coordinates with it.
  Every steps file in `steps/` is for this rig.
- **The fluxbox rig** (`run_rig.sh`) runs one steps file in a fresh container
  under fluxbox at 1680 × 1050 and tears it down. It was built for the AD104-K
  spike in November 2026, and AD104-M's Lab 01 shot of the library GDS was taken
  with it.

| File | What it is |
|---|---|
| `make_ws.sh` | Host side. Makes a workspace folder: `env.sh`, the plugin at a tag, and `PLUGIN_VERSION`. |
| `env.sh` | Goes into the workspace folder. Switches the PDK to sky130A, puts the plugin on `KLAYOUT_PATH`, and sets `KMP_PDKS`, `KMP_CACHE_DIR`, `KMP_DRC_MODE=flat` and `KMP_PY`, as the workspace's `common/.designinit` does for students. |
| `gui_container.sh` | XFCE rig, host side. Starts the container with the desktop and keeps it up. |
| `gui_desktop.sh` | XFCE rig, container side. Xvfb and XFCE; stops everything at the end. |
| `g.sh` | XFCE rig, host side. One step, a shell command or a steps file in the running container. |
| `kl.sh` | XFCE rig, container side. (Re)starts `klayout -e -n sky130A FILE` from the current folder. |
| `maximize.sh` | XFCE rig, container side. Maximises a window and waits until it fills the screen. |
| `run_rig.sh` | Fluxbox rig, host side. Starts one container, runs a steps file, tears everything down. |
| `rig.sh` | Container side, both rigs. The step language; for the fluxbox rig it also starts Xvfb, fluxbox and KLayout. |
| `steps/` | The course's steps files, one or more per lab and one for the guide pages (listed below). Every KLayout screenshot on a page comes from one of them. |
| `examples/magic_menu.steps` | XFCE rig: KLayout maximised with the Magic menu open, in one shot. |
| `examples/klayout_demo.steps` | Fluxbox rig: open a GDS with sky130A, Run DRC (Full), place a `sky130_magic` nfet. |
| `examples/start_with_tech.steps` | Fluxbox rig: start-up check for `klayout -e -n sky130A file.gds`. |

## The workspace folder

The container mounts a host folder at `/w`, standing in for the workspace's
`/foss/designs`, and sources its `env.sh` before anything runs. Both rigs take
it from `RIG_WS` and stop if that is not set. It holds `env.sh`, a `git archive`
of the klayout-magic-pcells plugin at one tag, so the plugin's own checkout is
only read, and a `PLUGIN_VERSION` file that records the tag. AD104-K uses v0.6.5.
From the root of the repo, make one outside it:

```bash
scripts/screenshots/klayout/make_ws.sh /tmp/kws /path/to/klayout-magic-pcells v0.6.5
```

```
/tmp/kws/env.sh
/tmp/kws/workspace-klayout/PLUGIN_VERSION
/tmp/kws/workspace-klayout/salt/klayout-magic-pcells/
/tmp/kws/work/
```

`PLUGIN_VERSION` has four lines: `tag`, `commit`, `tag-object` and `source`.
The plugin's cache goes to `/tmp/kws/.cache/`. A copy of a workspace folder
works as well as a new one.

Inside the container KLayout sees only `/w` and the image, so copy the course
files into `work/` first. Copy the whole `labs/` folder, because each lab's
`make` uses `labs/common/`:

```bash
cp -r labs /tmp/kws/work/
```

Files in the image, such as the PDK's GDS libraries, open by their path.

## The XFCE rig

Start the container in the background and wait for the desktop. Give each
person or job its own display number, which also names the container
(`kgui-71` for `:71`):

```bash
export RIG_WS=/tmp/kws RIG_OUT=/tmp/kshots RIG_DISPLAY=:71
scripts/screenshots/klayout/gui_container.sh &     # under a slot wrapper, if the machine has one
scripts/screenshots/klayout/g.sh ready             # prints the desktop's settings when it is up
```

Then drive it from the host. `RIG_CWD` is the folder in the container where
KLayout starts and `g.sh sh` runs (default `/w/work`); a lab's own folder is the
usual choice, because students start KLayout from there:

```bash
export RIG_CWD=/w/work/labs/lab-03-draw-an-inverter
G=scripts/screenshots/klayout/g.sh
$G kl gds/my_inv.gds                     # klayout -e -n sky130A gds/my_inv.gds
$G wait '^KLayout 0\.30.*my_inv\.gds' 120
$G ifwin '^Tip$' key Return
$G sh "/rig/maximize.sh '^KLayout 0\.30'"
$G click 401 32                          # the Magic menu
$G shot magic-menu                       # /tmp/kshots/magic-menu.png
$G sh 'make'                             # the lab's check, as the student runs it
$G steps scripts/screenshots/klayout/steps/l03.steps
$G stop                                  # the container then removes itself
```

A steps file can start KLayout itself with `sh /rig/kl.sh FILE` and maximise it
with `sh /rig/maximize.sh REGEX`; `examples/magic_menu.steps` does both. `g.sh
steps` takes only files in this folder, which the container sees as `/rig`.

The container stops on `g.sh stop`, after `GUI_SECS` (default 3500 s), or when
`RIG_TIMEOUT` (default 3700 s) kills it, and the rig stops KLayout, Magic and the
desktop first. Every container gets `--cpus 2 --memory 3g`. Check `docker ps`
when you are done. PNGs go to `RIG_OUT`, and the logs (Xvfb, XFCE, KLayout,
the rig's own, and `desktop.txt` with xfwm4's settings) to its `logs/`.

What the rig showed at 1280 × 800, first with plugin v0.6.2 in the run that
checked it (`examples/magic_menu.steps` and single steps on
`labs/common/test/v_base.gds`), and then with v0.6.3 in the steps files' runs:

- xfwm4 reports `placement_mode=center`, `double_click_action=maximize`, click to
  focus, and a work area of 1280 × 769 above a 31-pixel panel.
- KLayout opened in the top-left corner at its own size. It showed the layout
  9.8 s after it started on the first run and 5.3 s on the second. A fresh
  container asks the Tip question; Return answers Yes.
- `xdotool` reports KLayout's client area 29 px lower than xfwm4 draws it, so a
  click aimed at the title bar from the reported geometry misses.
  `maximize.sh` asks xfwm4 to maximise the window instead, which gives the same
  window as a student's double-click on the title bar (1280 × 745).
- Maximised, the Magic menu is at (401, 32), with its eight entries at y = 56,
  78, 103, 126, 151, 174, 199 and 221, as the re-spike measured.
- Run Magic DRC... opened with Style `drc(full)` and Mode Flat selected
  (`KMP_DRC_MODE=flat`), with the keyboard focus on the Style list, so Home and
  Down pick a style without opening the list. Return pressed OK in that dialog
  and in the result message boxes.
- With v0.6.3, the Marker Database Browser comes up below the menu bar when the
  result message closes: at its normal size its title bar is at y = 61 and its
  Close button at (846, 630), and the Magic menu at (401, 32) stays clear. A
  browser dragged elsewhere opens at the dragged position for the rest of the
  KLayout session (Labs 01 and 02 drag it to x = 7, Close at (490, 630)). One
  that was maximised comes back at about 583 × 625 with Close at about
  (880, 675), and its position moves a few pixels up or down from one check to
  the next. A click on the main window, the Magic menu included, puts the
  browser behind it until the next check. Under v0.6.2 the browser's title bar
  was at y = 28 to 55, over the Magic menu.
- Magic's netlist window and netgen's report open below the menu bar too,
  behind the browser, with their Close buttons at about (1050, 675); the steps
  files close them with `activate` and Escape. netgen's report is titled
  `netgen's report: <cell> against <subcircuit> in <schematic file>`.
- The LVS dialog opens over the middle of the main window, with Browse... at
  (914, 368) and OK at (824, 428). Return presses OK, even straight after
  Browse... has been used.
- Check generated layers and Run Magic DRC... wrote no file next to the layout;
  their reports stay in the plugin's cache.
- Restarting KLayout with `kl.sh` left one KLayout and one Magic process
  (the plugin's) running.

## The steps files

Every KLayout screenshot on the pages comes from one of these, run with the
XFCE rig in a container with a fresh copy of `labs/` in `RIG_WS/work/`. Each
file's header gives its `RIG_CWD` and the command line. Some also run `make`
in the lab folder, as the page does (`l02`, `l03` and the capstone's),
and the ones that draw leave the layout they built in the copy, where `make`
can grade it.

The coordinates in these files were measured in the 2026.08 image and have
not been run in 2026.11, and the screenshots on the pages are still from
2026.08. In a 2026.11 container with plugin v0.6.5, maximised at 1280 × 800,
KLayout 0.30.14 showed three things that move them:

- an `EM` menu between `Macros` and `Magic`, so the Magic menu sits at about
  (434, 32) instead of (401, 32);
- an `EM Export 0.4.0` panel docked on the right under `Layers` and `Layer
  Toolbox`, which leaves the Layers panel about three rows high;
- `EM Port`, `EM Ground`, `Split Region` and `EM Region` buttons at the end of
  the toolbar, which push the `sky130A` button into the `»` overflow.

The image's EM export Salt package (`klayout_em_export`) adds all three. The
Tip question still came first; no other question came up on opening
`sky130_fd_sc_hd__inv_1.gds`.

| Steps file | `RIG_CWD` (under `/w/work/labs`) | Shots |
|---|---|---|
| `l01.steps` | `lab-01-open-the-cell` | `ad104k-l01-01` to `-14` |
| `l01-library.steps` | `lab-01-open-the-cell` | `ad104k-l01-15`, `-16` |
| `l02.steps` | `lab-02-break-it-on-purpose` | `ad104k-l02-01` to `-10` |
| `l03.steps` | `lab-03-draw-an-inverter` | `ad104k-l03-01` to `-10`; starts with `make scaffold` |
| `l04a.steps` | `lab-04-buffer-and-and` | `ad104k-l04-01` to `-05` (Parts 1 to 6) |
| `l04b.steps` | `lab-04-buffer-and-and` | `ad104k-l04-06` to `-11` (Parts 7 and 8) |
| `l04c.steps` | `lab-04-buffer-and-and` | `ad104k-l04-12` (Part 9); run it after `l04b.steps` in the same session, and it ends with `make gen` |
| `l05.steps` | `lab-05-what-it-costs` | `ad104k-l05-01`, `-02` |
| `l05b.steps` | `lab-05-what-it-costs` | none: Part 9's extraction of the `my_inv_gen.gds` that `l04c.steps` saved |
| `cap1.steps`, `cap2.steps`, `cap3.steps` | `capstone-place-and-route` | `ad104k-cap-01` to `-09`; run the three in order in one session. `cap_gen.py` writes them |
| `g.steps` | the `labs` folder itself, `/w/work/labs` | `ad104k-g-*` |

## Pitfalls

These came up while the labs' steps files were written with plugin v0.6.2 and
re-run with v0.6.3, at 1280 × 800 under XFCE. The ones a student meets are on
the pages too.

- **One layout per KLayout.** With two or more layouts loaded, finishing a box
  with the Box tool (Return after the typed `w:` and `h:`) crashed KLayout
  0.30.11 with signal 11, with or without the plugin. With one layout loaded it
  never crashed. The steps files restart KLayout for each file.
- **File > Open loses the technology.** In a KLayout started with
  `klayout -e -n sky130A FILE`, a file opened with File > Open replaces the open
  one and shows bare layer numbers. Restart KLayout on the new file instead.
- **The first check waits for Magic.** The first check of a KLayout session
  starts Magic behind a progress window (`starting Magic`) with the same title
  as the result message, `Magic: <check>`, and Return there presses Cancel.
  Rather than that title, wait for something that comes with the result: the
  netlist file (`waitfile`), the netlist or report window, or the Marker
  Database Browser after closing the old one (`cap_gen.py` closes the old
  browser and waits for the new one at every check).
- **Object snap pulls clicks onto texts.** A pin box corner clicked near a text
  lands on the text's position, which can be off Magic's 5 nm grid and outside
  the box the text was meant to sit in. `l04c.steps` draws each pin box first,
  then the text in its middle.
- **Dialogs keep their last choice.** Run Magic DRC keeps its Style and Mode,
  and LVS with netgen keeps the schematic for each cell, even after KLayout is
  restarted in the same container. Set every field in the steps file rather
  than relying on what the dialog opens with.
- **Object snap.** At the zoom `F` gives, a corner clicked near another shape's
  edge can land on that edge, up to about 0.07 µm away. Zoom in with the wheel
  before clicking a corner near another shape.
- **The Text tool** shows its previous text under the pointer until the Text
  field gets Return; the click still places the text typed.
- **Box Properties** (`Q`) normalises the box after each field, so moving a box
  far takes two passes over its four corner fields.
- **The Instance tab** scrolls sideways when a long cell name is typed; drag its
  scrollbar back before clicking the fields under it.
- **The Run Magic DRC Style list** opens with the current entry over the field,
  so pick an entry with Home and Down rather than by a fixed position.
- **Starting KLayout with no file**, the Tip question can come a few seconds
  after the window, after it has been maximised.

## The fluxbox rig

From the root of the repo:

```bash
RIG_WS=/tmp/kws RIG_DISPLAY=:66 scripts/screenshots/klayout/run_rig.sh \
    scripts/screenshots/klayout/examples/start_with_tech.steps /tmp/kshots \
    -e -n sky130A /w/work/rig/my_inv.gds
```

Arguments after the output folder go to `klayout`. The demo was run with
`-nn /foss/pdks/sky130A/libs.tech/klayout/tech/sky130A.lyt`, which registers a
second copy of the technology (the toolbar shows `sky130A[1]`) because
`KLAYOUT_PATH` already has it; `-e -n sky130A file.gds` picks the registered
one and is what `examples/start_with_tech.steps` checks. The two examples open
`/w/work/rig/my_inv.gds`. The PNGs go to the output folder and the logs (Xvfb,
fluxbox, KLayout, the rig's own) to its `logs/` subfolder. Keep the output
folder outside the repo, and copy only the PNGs a page uses into
`docs/assets/img/`.

The demo run took 45 s in the spike. Each container is started with
`--cpus 2 --memory 3g` and wrapped in `timeout 900`, and the rig kills
KLayout, fluxbox and Xvfb before the container exits, so nothing is left
running even when a step fails. A failed step writes `FAILED-line<n>.png` and
stops the run.

For exploring, start a container that sleeps, run `rig.sh start -e ...` in it
with `docker exec`, and send single steps the same way (`rig.sh key r`,
`rig.sh shot name`). That is how the spike's 109 numbered shots were taken.
Stop it with `rig.sh stop` and `docker stop`.

## Step language

One step per line; `#` starts a comment. Arguments are split like a shell
command line, so quote anything with spaces or glob characters
(`type '*nfet_01v8*'`).

| Step | Does |
|---|---|
| `wait REGEX [S]` | Wait up to S seconds (default 30) for a visible window whose title matches. |
| `gone REGEX [S]` | Wait for it to close. |
| `activate REGEX` | Raise and focus it. |
| `ifwin REGEX STEP...` | Run STEP only if that window is up now (first-start dialogs). |
| `maximize REGEX` | Fluxbox rig: move to (0, 22) and size to the screen minus fluxbox's title bar and toolbar. Under XFCE use `sh /rig/maximize.sh REGEX`. |
| `click X Y [BUTTON]`, `dclick X Y`, `move X Y` | Pointer, absolute screen coordinates. |
| `wheel X Y N` | N wheel clicks down (negative N scrolls up). |
| `drag X1 Y1 X2 Y2` | Press, move in two steps, release. |
| `wclick REGEX DX DY` | Click relative to a window (see the geometry pitfall below). |
| `key KEYS...` | xdotool key names: `Return`, `ctrl+a`, `shift+f`, `Down`. |
| `type TEXT` | Type a string. |
| `shot NAME` | Whole screen to `NAME.png`. |
| `shotwin REGEX NAME` | One window only (good for dialogs). |
| `crop NAME WxH+X+Y NEW` | Cut a region out of an earlier shot. |
| `waitfile PATH [S]` | Wait for a non-empty file (a DRC report, say). |
| `since LABEL` | Log the seconds since KLayout was started. |
| `sleep S`, `sh CMD`, `log TEXT`, `windows` | `windows` lists visible windows with geometry. |

## Coordinates used by the fluxbox demo

With the main window maximised at 1680x1050: the menu bar is at y = 30, the
toolbar at y = 70 (Select x = 150, Box 436, Text 477, Path 520, Instance 576,
Partial 637, technology button 889 with its arrow at 930), File at x = 20,
Edit 56, View 97, Tools 280, Efabless sky130 457. In that menu Run DRC (Full)
is at y = 118 and Run LVS at y = 161. Everything else (dialog fields, tabs,
list rows) depends on dock widths and dialog sizes, so check against a fresh
`shot` before relying on a number from the spike.

## Pitfalls met in the spike

- **First-start "Tip" dialog.** A fresh container shows a modal *Tip* about
  showing only the top cell. Return presses its default button, Yes (show the
  full hierarchy). `ifwin '^Tip$' key Return` handles it.
- **fluxbox background popup.** On the first run fluxbox's `fbsetbg` opened an
  `xmessage` (`fbsetbg: Something we…`, cut off in the spike's first shot)
  that lands in every screenshot. `rig.sh start` writes a style overlay with
  `background: none` and kills any `xmessage` left over.
- **Initial window size.** KLayout opens at 800x600. `maximize` fixes it;
  without it every coordinate shifts.
- **`xdotool mousemove --sync` can hang.** It waits for a motion event, and
  blocks forever when the pointer is already at the target. The rig skips the
  move in that case and wraps every xdotool call in `timeout 10`.
- **Window geometry is off by the title bar.** Under fluxbox,
  `xdotool getwindowgeometry` reported the Tip dialog's y as 329 while its
  title bar was drawn at about 286 and its Yes button at y = 615. Prefer
  absolute coordinates read off a screenshot over `wclick`.
- **Dialogs remember their size.** After a PCell instance was opened in
  *Object Properties* the dialog came back at 1026x641 instead of 828x567 for
  a plain box, and clicks aimed at the small layout's fields landed in the
  wrong ones. Take a `shot` after opening a dialog before clicking in it.
- **Edits in Object Properties apply at once.** Typing a value and pressing
  Tab changes the shape; Escape and Cancel do not undo it. Use `u` (undo)
  afterwards.
- **Undo includes view changes.** Hiding or showing layers in the Layers panel
  is an undo step, so `u` may undo a visibility change instead of the edit you
  meant.
- **Non-modal browsers go behind the main window.** Activating the main window
  hides the Marker or Netlist Database Browser, and the next click lands on
  whatever is under it (in the spike, a Tool Options checkbox). `activate` the
  browser before clicking in it.
- **Return in a filter box presses the default button.** In the Marker
  Database Browser, Return in the Category filter opened *Configure*.
- **Tooltips need about 2 s of hover.** `move` then `sleep 2.5` before the
  `shot`.
- **Narrow docks.** The left dock opens 183 px wide, too narrow for the PCell
  form and the Instance options. `drag 187 600 640 600` widens it.
- **Hidden layers in a new layout.** The image's `klayoutrc` sets
  `hide-empty-layers`, so a new, empty layout shows an empty Layers panel.
- **Typed box size.** While drawing a box, Tab moves focus into the `w:` field
  that KLayout shows at the top left of the canvas; type, Tab, type, Return.
- **Timing.** In the rig, KLayout took 10 to 11 s from launch to a window with
  the layout loaded (`since` lines in the rig log). Under `klayout -zz` the same
  start-up took about 5 s, of which the PDK's efabless PCell autorun is about
  2.3 s and the plugin about 0.5 s. In batch, a PCell variant that is not
  cached took 31 ms (Magic generates it) and a cached one 3 ms; the plugin
  starts its Magic process at start-up. The GUI placement was not timed
  separately; in the demo the ghost appeared within the step's 2 s wait.
  Later, on the machine shared with other jobs, the same start took 26 s, so
  keep `wait` timeouts long (the examples use 120 s). Wait for the window
  title to show the file name, not just for the window.
- **High DPI.** Not tried. Xvfb runs at 96 dpi; the coordinates above are for
  that and for 1680x1050.
- **Screen size.** 1680x1050 is the image's own default `VNC_RESOLUTION`, not
  the workbench's: `workspace/scripts/start_vnc.sh` (line 10) starts the
  student desktop at 1280x800 unless `VNC_RESOLUTION` is set. The rig's
  default stays 1680x1050 because every coordinate here was measured at it;
  set `RIG_GEOM=1280x800` to see what a student sees, and take a `shot`
  before relying on any coordinate.
- **Display number.** `:57` by default. Give it with the colon
  (`RIG_DISPLAY=:66`); the Magic rig takes the bare number. Each container has
  its own `/tmp/.X11-unix`, so it only has to be unique among rigs in one
  container.
- **One container at a time.** The machine is shared; `run_rig.sh` runs one
  and removes it.
