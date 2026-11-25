# Scripts

Repo-level utilities for **AD104-K — Layout** (`uoftasic/ad104-k`).

Everything a student runs lives in `labs/<lab-id>/` and is driven by that
lab's `Makefile`. This directory is for repo maintenance only.

## Entry points

| Script | Purpose |
|--------|---------|
| `init-template.py` | Fill in course id / title / description after creating a repo from the template. Already run for this course. |
| `check_site.py` | After `quarto render docs`, check that every local link, image and `#anchor` in `docs/_site` resolves: `python3 scripts/check_site.py docs/_site`. CI runs it in `.github/workflows/site.yml`. |
| `figures/` | The scripts that draw the circuit figures in `docs/assets/img/` with schemdraw. `pip install -r scripts/figures/requirements.txt`, then `python3 scripts/figures/<name>.py` rewrites that figure's SVG |
| `screenshots/magic/` | The rig that takes the Magic screenshots on the lab pages. It runs a step file of mouse clicks and key presses against Magic in a container and writes PNGs: `scripts/screenshots/magic/shot.sh -o OUT scripts/screenshots/magic/steps/l03.sh`. Step files go in its `steps/`; functions and pitfalls are in its `README.md` |
| `screenshots/klayout/` | The rigs that take the KLayout screenshots, each with a workspace folder in `RIG_WS` that `make_ws.sh` makes. The XFCE rig takes AD104-K's: `gui_container.sh` keeps a container with the student desktop at 1280 × 800 up, and `g.sh` drives it one step or one steps file at a time. The fluxbox rig runs one steps file: `RIG_WS=WS scripts/screenshots/klayout/run_rig.sh STEPS OUT -e -n sky130A /w/work/FILE.gds`. Its `README.md` says how to make the folder and run each rig, and lists the step language |

## Conventions

- Prefer Python; layout tooling belongs in `labs/<id>/tcl/` and `labs/<id>/src/`.
- No secrets in the repo.
- Document new scripts here when you add them.
