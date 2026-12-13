#!/usr/bin/env python3
"""Test checker for the shared pieces: an inverter's DRC counts, LVS line and
layers check, read the way a K lab's src/check.py reads them. It passes when
both DRC counts are 0, netgen matches with no property errors, and the layers
check has no finding.

    python3 check_inv.py CELL
"""
from __future__ import annotations

import os
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
RESULTS = HERE / "results"
sys.path.insert(0, str(pathlib.Path(os.environ.get("AD104_COMMON", HERE.parent)) / "src"))
import kcheck  # noqa: E402


def property_errors(text: str) -> list[str]:
    """netgen's property errors, one line per device parameter: a transistor wired
    as in the schematic, with another W or L. netgen still ends with "Circuits
    match uniquely." for these, then says "Property errors were found." (for a
    cell inside the block, it lists the cell under "The following cells had
    property errors:" instead), so a match alone is not a pass."""
    found, cell, device = [], "", ""
    lines = text.splitlines()
    for i, line in enumerate(lines):
        if line.startswith("Subcircuit summary:") and i + 1 < len(lines):
            m = re.match(r"Circuit 1:\s*(\S+)", lines[i + 1])
            cell = m.group(1) if m else ""
        m = re.match(r"(\S+?):(\S+) vs\. \S+?:(\S+):$", line)
        if m:
            kind = next((k for k in ("nfet", "pfet") if k in m.group(1)), m.group(1))
            # A device in a subcell the cell places reads "n0/sky130_fd_pr__nfet_01v8:0": keep "n0".
            name, ref = (n.split("/")[0] if "/" in n else "X" + n for n in m.group(2, 3))
            device = (f"{kind} {name} in {cell}", ref)
            continue
        m = re.match(r"\s+(\w+) circuit1:\s*(\S+)\s+circuit2:\s*(\S+)", line)
        if m and device:
            name, unit = {"w": ("W", " um"), "l": ("L", " um")}.get(m.group(1).lower(), (m.group(1), ""))
            found.append(f"{device[0]}: {name} = {m.group(2)}{unit}, and {m.group(3)}{unit} "
                         f"in the schematic ({device[1]})")
    if not found and re.search(r"Property errors were found|with property errors|cells had property errors", text):
        found.append("netgen found property errors. Read the lines after \"with property errors\" in the report.")
    return found


def main() -> int:
    cell = sys.argv[1] if len(sys.argv) > 1 else "my_inv"
    report = RESULTS / "report.txt"
    if not report.exists():
        print("FAIL  " + (kcheck.gds_error(RESULTS) or "results/report.txt is missing. Read results/magic.log."))
        return 1
    rep = dict(line.split(" ", 1) for line in report.read_text().splitlines()
               if line.startswith(("DRC_FAST", "DRC_FULL")))
    lvs = (RESULTS / "lvs.report").read_text() if (RESULTS / "lvs.report").exists() else ""
    m = re.search(r"Final result:\s*(.+)", lvs)
    verdict = m.group(1).strip() if m else "netgen wrote no report"
    props = property_errors(lvs) if "Circuits match uniquely" in verdict else []
    lines, problems = kcheck.layers(RESULTS, cell)

    print()
    print(f"      DRC, default rule set  {rep.get('DRC_FAST')}")
    print(f"      DRC, full rule set     {rep.get('DRC_FULL')}")
    print(f"      LVS                    {verdict}")
    for p in props:
        print(f"        {p}")
    print("\n".join(lines))
    print()
    if rep.get("DRC_FAST") != "0" or rep.get("DRC_FULL") != "0":
        problems.insert(0, f"DRC: {rep.get('DRC_FAST')} under the default rule set, {rep.get('DRC_FULL')} under the full one.")
    if "Circuits match uniquely" not in verdict:
        problems.insert(0, f"LVS: {verdict}")
    elif props:
        problems.insert(0, f"LVS: {verdict} Property errors: " + "; ".join(props))
    if not problems:
        print("PASS  DRC 0 and 0, netgen matches, and the layers check has no finding.")
        return 0
    print("FAIL  " + problems[0])
    for extra in problems[1:]:
        print()
        print("      " + extra)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
