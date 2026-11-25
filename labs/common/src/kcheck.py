#!/usr/bin/env python3
"""Pieces that every AD104-K checker shares.

A lab's src/check.py imports this file from the folder that make passes in
AD104_COMMON (labs/common/kcheck.mk):

    sys.path.insert(0, str(pathlib.Path(os.environ.get("AD104_COMMON", ROOT.parent / "common")) / "src"))
    import kcheck

and calls

    kcheck.gds_error(RESULTS)
        The reason the GDS reader (tcl/read_gds.tcl) gave for stopping, or None.

    lines, problems = kcheck.layers(RESULTS, "my_inv")
        Reads results/my_inv.layers.json, which the plugin's generated-layers
        check writes ($(call ad104_layers,...) in kcheck.mk). `lines` are the
        lines to print in the checker's summary; `problems` are FAIL texts in
        the checkers' format (continuation lines indented six spaces), empty
        when the check passes.

Every F1, F2, F3 and F4 finding is a failure. F1, F2 and F4 are listed before
F3, because a missing implant also drops the contacts on that diffusion, and
the F3 items say so. Other findings that are not information, such as
"Magic reads nothing in this cell", fail too, and come first. Items the plugin
marks as information (F5, the device list) are not failures, and neither are
its findings about the exported file, which the JSON does not list.

Run on its own, it prints what a checker would:

    python3 kcheck.py layers RESULTS CELL
"""
from __future__ import annotations

import json
import os
import pathlib
import sys
import textwrap

# The plugin's category names, as Magic > Check generated layers shows them in
# KLayout's Marker Database Browser.
CATEGORY = {
    "F1": "implant or marker stops short",
    "F2": "transistor Magic reads as another device or none",
    "F3": "shape Magic drops",
    "F4": "conductor Magic adds",
}
ORDER = ("F1", "F2", "F4", "F3")
SHOWN = 6  # findings quoted in full; the rest are counted

DEFAULT_KMP_PY = "/foss/designs/klayout/salt/klayout-magic-pcells/python"


def _wrap(text: str) -> str:
    """One FAIL text in the checkers' layout: 72 columns, continuation lines indented six."""
    out = []
    for para in text.split("\n"):
        out.extend(textwrap.wrap(para, width=72) or [""])
    return "\n      ".join(out)


def _row(label: str, value: str) -> str:
    return f"      {label:<23}{value}"


def gds_error(results: pathlib.Path) -> str | None:
    """The reason tcl/read_gds.tcl stopped on the student's file, if it did."""
    path = pathlib.Path(results) / "gds_error.txt"
    if path.exists():
        return path.read_text().strip()
    return None


def _plugin_missing() -> str | None:
    kmp_py = os.environ.get("KMP_PY", DEFAULT_KMP_PY)
    if (pathlib.Path(kmp_py) / "klayout_magic_pcells" / "__init__.py").exists():
        return None
    return kmp_py


def _last_line(path: pathlib.Path) -> str:
    if not path.exists():
        return ""
    lines = [l.strip() for l in path.read_text(errors="replace").splitlines() if l.strip()]
    return lines[-1] if lines else ""


def layers(results: pathlib.Path, cell: str) -> tuple[list[str], list[str]]:
    """Summary lines and FAIL texts from the generated-layers check of `cell`."""
    results = pathlib.Path(results)
    path = results / f"{cell}.layers.json"
    log = results / f"{cell}.layers.log"
    label = "layers check"

    if not path.exists():
        missing = _plugin_missing()
        if missing:
            return [_row(label, "did not run")], [_wrap(
                "The layers check needs the klayout-magic-pcells plugin, and there is "
                f"none in {missing}. Update the workspace and load it again, then run "
                "make again:"
                "\n    cd /foss/designs && git pull"
                "\n    . /foss/designs/common/.designinit"
            )]
        why = _last_line(log)
        return [_row(label, "did not run")], [_wrap(
            "The layers check did not run"
            + (f": {why}" if why else "")
            + f"\nRead results/{log.name}."
        )]

    data = json.loads(path.read_text())
    if data.get("status") == 2:
        return [_row(label, "did not run")], [_wrap(
            f"The layers check could not check your layout: {data.get('summary', '')}"
            f"\nRead results/{log.name}."
        )]

    items = [f for f in data.get("findings", []) if not f.get("information")]
    found = [f for f in items if f.get("check") in CATEGORY]
    counts = {c: sum(1 for f in found if f["check"] == c) for c in ("F1", "F2", "F3", "F4")}
    lines = [_row(label, ", ".join(f"{c} {n}" for c, n in counts.items()))]
    # Anything else that is not information, such as "Magic reads nothing in
    # this cell" (check "empty"), is quoted first.
    problems = [_wrap(f"Check generated layers: {f['text']}") for f in items if f.get("check") not in CATEGORY]
    if not found:
        return lines, problems

    found.sort(key=lambda f: ORDER.index(f["check"]))
    for f in found[:SHOWN]:
        problems.append(_wrap(f"Check generated layers, {f['check']} ({CATEGORY[f['check']]}): {f['text']}"))
    rest = len(found) - SHOWN
    if rest > 0:
        problems.append(_wrap(
            f"{rest} more finding{'s' if rest > 1 else ''} of the layers check. Magic > Check "
            f"generated layers in KLayout lists them all, or read results/{path.name}."
        ))
    else:
        problems.append(_wrap(
            "Magic > Check generated layers in KLayout shows the same findings on your "
            "layout, with a marker on each."
        ))
    return lines, problems


def main(argv: list[str]) -> int:
    if len(argv) != 4 or argv[1] != "layers":
        print(__doc__.split("Run on its own")[0].strip(), file=sys.stderr)
        print("\nusage: kcheck.py layers RESULTS CELL", file=sys.stderr)
        return 2
    lines, problems = layers(pathlib.Path(argv[2]), argv[3])
    print("\n".join(lines))
    if problems:
        print()
        print("FAIL  " + problems[0])
        for p in problems[1:]:
            print()
            print("      " + p)
        return 1
    print()
    print("ok    no F1 to F4 findings")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
