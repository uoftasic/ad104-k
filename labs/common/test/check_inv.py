#!/usr/bin/env python3
"""Test checker for the shared pieces: an inverter's DRC counts, LVS line and
layers check, read the way a K lab's src/check.py reads them. It passes when
both DRC counts are 0, netgen matches, and the layers check has no finding.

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
    lines, problems = kcheck.layers(RESULTS, cell)

    print()
    print(f"      DRC, default rule set  {rep.get('DRC_FAST')}")
    print(f"      DRC, full rule set     {rep.get('DRC_FULL')}")
    print(f"      LVS                    {verdict}")
    print("\n".join(lines))
    print()
    if rep.get("DRC_FAST") != "0" or rep.get("DRC_FULL") != "0":
        problems.insert(0, f"DRC: {rep.get('DRC_FAST')} under the default rule set, {rep.get('DRC_FULL')} under the full one.")
    if "Circuits match uniquely" not in verdict:
        problems.insert(0, f"LVS: {verdict}")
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
