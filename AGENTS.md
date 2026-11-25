# Agent guide — UofT ASIC course repos

You are working in a **course repository** for the UofT ASIC Team (`uoftasic`): pedagogical materials for IC / RTL / FPGA / open-source ASIC flows. The site under `docs/` is built with Quarto and published on GitHub Pages by `.github/workflows/site.yml`. Runnable work lives outside `docs/`.

Optimize for **clear student learning paths**, not template maintenance. Prefer concrete labs and notes students can follow end-to-end over meta documentation.

## Goals

- Teach IC development skills: RTL (SystemVerilog/Verilog), simulation, synthesis, FPGA bring-up, and/or open ASIC flows (e.g. Yosys, LibreLane, SKY130) as the course requires.
- Keep each lab **self-contained**, in the [lab writeup shape](#lab-writeup-shape) below.
- Keep guide pages (`docs/guide/`) **reading only**: concepts, figures, worked examples. Commands and activities belong in the lab writeups; a guide page points to the lab part where the student does it.
- Keep the **Course path** table on `docs/index.md` (alternating Read and Do rows, in the [Course path format](#course-path-format) below), the sidebar in `docs/_quarto.yml` and the chapter list in `docs/_quarto-pdf.yml` in the same order.
- Separate **what students read** (`docs/`) from **what they run** (`labs/`, `scripts/`, `notebooks/`).
- Never publish grades, solution keys, or PII under `docs/`. Put keys in `labs/**/solutions/` and gitignore them on student forks when policy requires.

## Layout (do not fight this)

| Path | Published? | Put here |
|------|------------|----------|
| `docs/` | Yes | Guides, lab writeups, figures for the site |
| `docs/guide/` | Yes | Conceptual notes (flows, tools, theory) |
| `docs/labs/` | Yes | Lab writeups only (`lab-NN-*-overview.md`) |
| `docs/assets/img/` | Yes | Small diagrams / waveforms for docs |
| `labs/<lab-id>/` | No | HDL, Python, testbenches, local data, graders |
| `scripts/` | No | Course utilities / automation |
| `notebooks/` | No | Exploratory or assignment notebooks |
| `data/`, `figures/` | No | Shared datasets / source figures |

Site wiring: `docs/_quarto.yml` (site, sidebar, navbar, per-page PDFs), `docs/_quarto-pdf.yml` (the whole course as one PDF) and `docs/_filters/course.lua` (turns `<details>` answers into collapsible callouts, and in PDFs moves them to an Answers section at the end of each page). The home page is `docs/index.md`. Math: `$inline$`, `$$display$$`.

## Lab writeup shape

Every `docs/labs/*-overview.md` follows this order:

1. What you'll build or measure, in two or three lines, and a link to the package.
2. **Before you start**: the guide pages to read first, and any setup.
3. **Time**: an estimate that leaves out optional parts, or gives their time separately.
4. Numbered parts. Each part opens with the one question it answers, has numbered steps (split or trim a part that runs past about eight), and ends in a "You should see" check with the numbers or output the student should get.
   - At least one required part has the student produce something: edit a file or a layout, draw a cell, or work out a number and write it down before a later step checks it.
   - Where the student can reasonably predict a result, have them write the prediction down before they run the command.
   - When a check would also explain *why*, ask the why as a question at that step and put the answer in a collapsed block directly under it. Keep the blank lines:

     ```html
     <details>
     <summary>Answer</summary>

     The answer, with Markdown and $math$ as usual.

     </details>
     ```

   - Optional parts go after the required ones, with "(optional)" in the header. No required part may depend on one.
5. **Finishing**, with three things in this order:
   - "You're done when": one checkable line about the student's own work, not about the shipped package passing.
   - "Questions", if any: ones the student answers from their own work, each with a collapsed answer or a pointer to the step that answers it.
   - "Submit": what to submit, or "nothing for this lab".
6. **Going further (optional)**, if there is any.
7. A last line: "Next on the Course path: read …, then do …".

The page title is `# Lab NN: Title` (`# Capstone: Title` for the capstone), and the sidebar entry uses the same words.

Lab 01's Part 1 is "Load the course". It links [IC101 Lab 03](https://uoftasic.com/ic101/labs/lab-03-launch-the-workbench-overview.html) for the workbench itself, then loads `.designinit`, runs `mod add`, and checks the tool versions the course's printed outputs depend on. Its troubleshooting lists only the rows IC101 does not cover, and links IC101's [Troubleshooting](https://uoftasic.com/ic101/reference/troubleshooting.html) page for the rest.

## GUI-first labs

AD104-K's labs teach KLayout the way layout engineers use a layout editor: with the mouse, keys, menus and dialogs. The student draws, checks and fixes in KLayout, and runs Magic's DRC and extraction and netgen's LVS from the `Magic` menu that the klayout-magic-pcells plugin adds; `make` only grades the saved GDS and resets the starting files. The workspace pins the plugin (v0.6.3, in `/foss/designs/klayout/salt/klayout-magic-pcells`). Check every lab step against these rules.

- **No finished geometry.** No step gives a rectangle's coordinates, a script, or a list of commands to paste. Absolute positions belong in `tcl/`, `src/` and `solutions/` only. A page may quote positions the student reads off a shipped or foundry cell (with `Q` or the status bar), never the position of a shape the student draws.
- **Targets, not coordinates.** A drawing step says what the shape must achieve: its size where the size is the lesson (W = 0.65 µm, L = 0.15 µm, a 0.17 × 0.17 µm contact), the rule values it must meet (`li.5`, an overhang ≥ 0.08 µm on both sides of one axis), and where it sits relative to shapes already on screen. The student picks the coordinates.
- **Name the tool action.** Every step that changes, checks or saves the layout names the menu path with its exact label (`Magic → Run Magic DRC...`), the key (`R`), the mouse action or the dialog and its fields. Every Run Magic DRC step names `Style` (`drc(full)`, or `drc(fast)` where the step compares the two) and `Mode` (`Flat`), because the dialog keeps the last choice; the first one in a lab also names `Area` (`Whole cell`).
- **Show it once.** The first time the course uses an action, its step has a screenshot: the menu open, the dialog filled in, or the result on screen. Later uses get none, and a later lab says which earlier lab showed it.
- **Type only what engineers type.** The student types these, each as a numbered step that says what it does, and nothing else:
  - `klayout -e -n sky130A gds/<cell>.gds &`, from the lab's folder; also `klayout -e -n sky130A &` with no file for a new layout (Lab 04 Part 7), and `klayout -n sky130A <library>.gds &`, KLayout as a viewer, to browse the foundry's library (Lab 01 Part 9);
  - in KLayout, sizes and values in its own fields: the Box tool's `w:` and `h:` after clicking the lower-left corner (a size, never a position), corners in Object Properties (`Q`) when fixing a shape, text in the Text tool, PCell parameters;
  - netgen's `lvs` in a terminal (Lab 04 Part 6, which shows the command in full and explains each argument);
  - `cat`, `grep`, `head`, `ls`, `diff` or a text editor, to read files;
  - the `make` targets below.
- **`make` checks and starts over.** `make` reads the file the student saved, never the screen. Every Magic run in a check deletes its report and `results/*.ext` first (`labs/common/kcheck.mk`), so a failed run can't leave an old result behind. Pages use `make`, `make layout`, `make gen`, `make scaffold`, `make reset`, `make cells`, `make mine`, `make table` and `make clean`, and mention `make ref`, `make refcheck` and `make solutions` only under Going further. The student does the rest in the tool, or types the command.
- **A full loop in the tool.** In each lab the student changes the layout, runs `Run Magic DRC...`, fixes what it reports, runs `Extract with Magic...` and `LVS with netgen...`, reads the result, and only then saves and runs `make`. Lab 03 adds `Check generated layers` for the implants, `npc` and `hvtp` the student draws, and `Check ports` for pins, which Lab 04 Part 9 and the capstone use again. Labs 01 and 05 have no drawing step.
- **"You should see" can't depend on the student's coordinates.** Give counts only for fixed cells: Lab 01's foundry cell, Lab 02's cells before any fix, the capstone's bare placement and Lab 05's reference cell. Elsewhere give verdict lines, device lines, port lists and rule names. Run Magic DRC's message leads with Magic's own count of errors, the one `make` prints (`Magic counts 3 DRC errors in ...`), then the report's count of error markers, which can be larger because Magic can mark one error with several boxes; a page that quotes a count says which one it is.
- **Save before every `make`.** `File → Save` writes a file opened from disk at once, with no dialog, and the `[+]` in the window title goes. A new layout saved under a name (`File → Save As`, Lab 04 Part 7) opens Save Layout Options, which needs `OK`. `Ctrl+S` belongs to a library-manager plugin in this image and fails, so pages never use it. The Magic menu's checks read the layout as it is in KLayout, saved or not.
- **Keep the goals, numbers, checkers and solutions.** The widths and lengths (W = 0.65 and 1.00 µm, L = 0.15 µm), the rule names and values, the reference cells, `solutions/` and the PASS/FAIL logic of each `src/check.py` stay. In this course the student files and solutions are GDS, written by Magic from the same `tcl/` scripts as AD104-M or by the `src/build_*.py` scripts, and `make` grades them with Magic and netgen, as AD104-M does. `labs/lab-03-draw-an-inverter/spice/my_inv_sch.spice` is frozen: IC102-A copies it. IC102-A vendors `inv_ref.mag` from AD104-M (at commit `b89a8b8`), not from this repo.
- **Every output on a page comes from a run.** Counts, messages and screenshots come from doing the step in the workbench image with the plugin at the version the workspace pins, never from memory or a design note. When the pin moves to a new plugin release, re-run every step that quotes the plugin's text. A plugin bug goes to the plugin's maintainer, not into a course workaround; a page mentions one only where students have to deal with it.

KLayout habits every lab shares:

- Start KLayout from a terminal in the lab's folder, with the file named on the command line. A file opened with `File → Open` replaces the open one and gets no technology, so its layers show as bare numbers. Open one layout per KLayout window: with two layouts loaded, finishing a box with the Box tool crashed KLayout 0.30.11. Lab 05, which draws nothing, opens two cells as tabs on purpose.
- Wait until the file name shows in the window title. A new workbench asks the `Tip` question first (answer `Yes`). Maximise the window by double-clicking its title bar.
- After every check, the result message closes and the Marker Database Browser comes up in front of the drawing, just below the menu bar, so the `Magic` menu stays in reach. It opens at its normal size after every check, even when the student maximised it last time; a step that needs a finding's lines whole has the student maximise it again. Pages say to close it where it covers what the next step needs: the drawing, or the netlist and report windows behind it.
- The Layers panel hides empty layers. Lab 03 Part 3, the first page that draws on a new layer, has the student untick `Hide Empty Layers`.
- KLayout draws only the top level of a hierarchy, with each cell or PCell as a named frame, until `Shift+F`.
- Clicks snap to the grid and, near a shape, to its edges and corners. That is how a pin box lands exactly on a pin, and it is also how a corner meant for 0.07 µm from an edge ends up on the edge; pages say to zoom in before clicking a corner near another shape.
- The workbench desktop is 1280 × 800 by default, and every dialog the labs open fits on it. Getting-started mentions `VNC_RESOLUTION=1680x1050 ./scripts/start_vnc.sh` for a larger desktop.
- Lab 01's troubleshooting and getting-started's problems table cover KLayout opening with no `sky130A` technology or no `Magic` menu (`.designinit` didn't run in that terminal, or `KMP_MENU=0` is set). Other labs don't repeat them.

Screenshots are PNG crops named `docs/assets/img/ad104k-<lab>-<nn>-<slug>.png` (`<lab>` is `l01` to `l05` or `cap`; guide images are `ad104k-g-<slug>.png`), each with alt text and a caption that says what to look at. Each one comes from a committed steps file in `scripts/screenshots/klayout/steps/`, run with the XFCE rig at 1280 × 800 that `scripts/screenshots/klayout/README.md` describes. The figures that show geometry rather than a tool (`ad104-magic-side-by-side.png`, `ad104-siliwiz.png` and the SVGs from `scripts/figures/`) keep their names. Lab times on the pages and in the Course path are estimates, and the pages say so.

## Course path format

```
| # | | What | Time |
|---|---|---|---|
| 1 | Read | [Page](guide/page.md) · [Page](guide/page.md) | 45 min |
| 2 | Do | [Lab 01: Title](labs/lab-01-...-overview.md). One sentence on what you'll do. | 1.5 h |
```

- Read and Do are plain text. Lab titles use a colon and match the lab page's title and its sidebar entry.
- Every Do row ends with one sentence on what you'll do.
- The row times add up to the course total on the home page. Optional parts are not counted.

## Adding a lab (preferred unit of coursework)

Lab IDs: `lab-NN-short-name` (e.g. `lab-02-counter-sv`).

1. Create `labs/<lab-id>/` with at least:
   - `README.md` — points at the writeup on the site and how to run
   - `src/` — HDL / Python / entrypoints
   - `data/` — small inputs (large binaries → Git LFS or external)
   - `requirements.txt` or tool notes when needed
2. Add `docs/labs/<lab-id>-overview.md` in the [lab writeup shape](#lab-writeup-shape).
3. Add a Do row for it to the Course path table in `docs/index.md` in the [Course path format](#course-path-format), update the course total, and add the writeup to the sidebar in `docs/_quarto.yml` and the chapters in `docs/_quarto-pdf.yml` in the same position (and to the navbar in `_quarto.yml` only if it belongs in top nav).
4. Cross-link: writeup → GitHub `labs/<lab-id>/`; package README → `docs/labs/<lab-id>-overview.md`.

Writeups explain and packages run, so don't paste long HDL into site pages; reference the files under `labs/` instead.

## Adding a guide page

1. Add kebab-case Markdown under `docs/guide/` (e.g. `yosys-synth.md`). Reading only: no required commands.
2. Add it to the right Read row of the Course path in `docs/index.md`, and add it to the sidebar in `docs/_quarto.yml` and the chapters in `docs/_quarto-pdf.yml` in the same position.
3. Images under `docs/assets/img/`, linked with paths relative to the page you are writing in (`../assets/img/x.png` from a guide or lab page).
4. Link between pages with paths relative to the page you are writing in (`../guide/x.md` from a lab), which is how Quarto resolves them; use GitHub URLs for `labs/` and `scripts/`.

## Pedagogy checklist (use when authoring)

- State **learning objectives** in student language (“You will synthesize a counter and inspect the netlist”).
- Assume a clone of this repo and the course’s documented workbench; do not bundle Docker in every lab unless the course already does.
- For EDA-heavy work (LibreLane / SKY130 / IIC-OSIC-TOOLS), use the **team workbench** that IC101 sets up. Link IC101 Lab 03 rather than repeating its setup, and don't invent a one-off container story.
- Keep procedures copy-pasteable (`cd`, install, simulate/synth, check artifact), except drawing and checking in a layout tool, which follow [GUI-first labs](#gui-first-labs).
- Define **expected results** (printout, waveform check, area/timing ballpark, golden hash) so students know they succeeded.
- Progress difficulty across labs; reuse naming and directory conventions so later labs feel familiar.
- Prefer small, inspectable designs over opaque blobs; when using IP or PDK artifacts, keep secrets and huge binaries out of git.

## Tooling norms

- Python helpers and graders: under `labs/<id>/src/` or `scripts/`; list entry points in the nearest `README.md`.
- SystemVerilog/Verilog: under `labs/<id>/src/` (or `rtl/`, `tb/` if you split; stay consistent within the course).
- Heavy outputs (GDS, large FSDB/VCD, PDK caches): local `results/` or LFS, never under `docs/`.
- Preview docs locally: `quarto preview docs` → http://localhost:4200

## What not to do

- Do not add maintainer-only pages to the published site (contributing guides, template notes, notation stubs “for debugging”).
- Do not put solution keys or rubrics in `docs/`.
- Do not replace student-facing content with template/bootstrap instructions; point humans at `CONTRIBUTING.md` / `TEMPLATE.md` only when they are bootstrapping or changing repo conventions.
- Do not change org assumptions: GitHub org is `uoftasic`; course id matches the repo name.

## Quick references

- Repo conventions: `CONTRIBUTING.md`
- Bootstrap tokens / Pages checklist: `TEMPLATE.md`
- Sample lab shape: `labs/lab-01-open-the-cell/` + `docs/labs/lab-01-open-the-cell-overview.md`
