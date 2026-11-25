# Scripts

Repo-level utilities for **AD104-K — Layout** (`uoftasic/ad104-k`).

Everything a student runs lives in `labs/<lab-id>/` and is driven by that
lab's `Makefile`. This directory is for repo maintenance only.

## Entry points

| Script | Purpose |
|--------|---------|
| `init-template.py` | Fill in course id / title / description after creating a repo from the template. Already run for this course. |
| `check_site.py` | After `quarto render docs`, check that every local link, image and `#anchor` in `docs/_site` resolves, and that every page has the navbar's link to https://edu.uoftasic.com/: `python3 scripts/check_site.py docs/_site`. CI runs it in `.github/workflows/site.yml`. |
| `figures/` | The scripts that draw the circuit figures in `docs/assets/img/` with schemdraw. `pip install -r scripts/figures/requirements.txt`, then `python3 scripts/figures/<name>.py` rewrites that figure's SVG |
| `screenshots/klayout/` | The rigs that take the KLayout screenshots on the pages, each with a workspace folder in `RIG_WS` that `make_ws.sh` makes. The XFCE rig takes every KLayout screenshot on the pages: `gui_container.sh` keeps a container with the student desktop at 1280 × 800 up, and `g.sh` drives it one step or one steps file at a time, such as `scripts/screenshots/klayout/g.sh steps scripts/screenshots/klayout/steps/l03.steps`. Each page's shots come from a steps file in its `steps/`. The fluxbox rig runs one steps file in a fresh container: `RIG_WS=WS scripts/screenshots/klayout/run_rig.sh STEPS OUT -e -n sky130A /w/work/FILE.gds`. Its `README.md` says how to make the folder and run each rig, lists the steps files and the step language, and has the pitfalls met so far |

## Conventions

- Prefer Python; layout tooling belongs in `labs/<id>/tcl/` and `labs/<id>/src/`.
- No secrets in the repo.
- Document new scripts here when you add them.
