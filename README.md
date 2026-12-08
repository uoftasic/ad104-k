# AD104-K — Layout

Draw a CMOS inverter as a chip layout in KLayout and get it through DRC and LVS,
then place and route four standard cells by hand. Students work in KLayout's GUI,
with the mouse, keys, menus and dialogs, and run DRC, extraction and LVS
themselves from the Magic menu that the klayout-magic-pcells plugin adds to
KLayout. Each lab's `make` grades the result with Magic and netgen. This is the
KLayout version of AD104 and the version going forward; the Magic version,
AD104-M, is at <https://uoftasic.com/ad104-m/>.

**Published at <https://uoftasic.com/ad104-k/>.** Part of the
[UofT ASIC Team](https://uoftasic.com) education materials. Students start at the
Course path on the course home page, which alternates guide pages to read with
labs to do.

| | |
|---|---|
| **Track** | Analog |
| **Prerequisites** | IC101 → AD101 → AD102 → AD103 |
| **Workbench** | `hpretl/iic-osic-tools:2026.11` — KLayout 0.30.14, Magic 8.3.706, netgen 1.5.332, ngspice 47; klayout-magic-pcells v0.6.5 from the workspace |
| **Time** | About 20 hours, self-paced |

## Quick start

```bash
. /foss/designs/common/.designinit
mod add ad104-k && mod ad104-k
cd labs/lab-01-open-the-cell && make      # ends in PASS
```

Every lab's `Makefile` pins `PDK=sky130A` and runs Magic with the PDK's own
`sky130A.magicrc`, and every lab ends in `PASS` or `FAIL` with a reason. Some
checks need the workspace from IC101 as well: Lab 03's `make` and Lab 04's
`make gen` run the klayout-magic-pcells plugin's generated-layers check from
`/foss/designs/klayout/salt/klayout-magic-pcells`, and Lab 01's `make` checks
that KLayout starts with the `sky130A` technology and the plugin's
`sky130_magic` library, which needs `.designinit` in that terminal. IC101 sets
up the workbench; Lab 01 loads this course into it and checks the tool
versions.

## Labs

| | | Runs in |
|---|---|---|
| [Lab 01](labs/lab-01-open-the-cell/) | Open a cell you did not draw: DRC, extract and LVS the foundry's own inverter | 5 s |
| [Lab 02](labs/lab-02-break-it-on-purpose/) | Five broken layouts, five real SKY130 rules, one of them invisible | 4 s |
| [Lab 03](labs/lab-03-draw-an-inverter/) | Draw a DRC-clean, LVS-clean CMOS inverter from an empty frame | 1 s |
| [Lab 04](labs/lab-04-buffer-and-and/) | A buffer and an AND gate, out of cells you already have, and an inverter from the plugin's PCells, which Magic's device generator draws | 10 s |
| [Lab 05](labs/lab-05-what-it-costs/) | The Lab 03 reference cell against the foundry's, with parasitics | 40 s |
| [Capstone](labs/capstone-place-and-route/) | Place and route four standard cells, then find $f_{\max}$ | 13 s |

## Repository layout

| Path | |
|---|---|
| `docs/` | the published site, built with Quarto (`docs/_quarto.yml`) |
| `docs/guide/` | guide pages: reading only, no commands to run |
| `docs/labs/` | lab writeups: numbered parts that students work through in the tools |
| `labs/<id>/gds/` | GDS layouts: the files you open, edit and save in KLayout |
| `labs/<id>/tcl/` | the Magic scripts `make` runs to write the starting files and grade yours, written to be readable |
| `labs/<id>/spice/` | schematic netlists for LVS, and testbenches |
| `labs/<id>/src/` | Python checkers, deck generators and the scripts that build the reference GDS files |
| `labs/<id>/solutions/` | reference layouts, and a README arguing about the decisions in them |
| `labs/<id>/results/` | generated, gitignored |
| `labs/common/` | not a lab: the pieces every lab's `make` shares to grade a GDS file (`labs/common/README.md`) |
| `scripts/screenshots/klayout/` | the rig that takes the KLayout screenshots on the pages, and the steps file each shot comes from |

## Preview the site locally

You need [Quarto](https://quarto.org/docs/get-started/) 1.11:

```bash
quarto preview docs                            # -> http://localhost:4200
quarto render docs --profile pdf --to typst    # whole course as one PDF in docs/_book/
```

## Publishing

GitHub Pages is set to **Source: GitHub Actions**. On every push to `main`
that touches `docs/`, `scripts/check_site.py` or the workflow itself,
`.github/workflows/site.yml` renders the site with
Quarto, renders the course PDF, checks every local link and anchor with
`scripts/check_site.py`, and deploys `docs/_site`, which includes a PDF of
every page.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`AGENTS.md`](AGENTS.md).
Questions: the [team Discord](https://discord.gg/hrJnP5UsGz).

## Licence

[MIT](LICENSE).
