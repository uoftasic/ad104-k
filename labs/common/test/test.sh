#!/bin/bash
# The cases of `make test`. Each case runs `make check` on one layout and looks
# at its exit status and for one line of its output. Each case's output is kept
# in results/test-<case>.txt.
#
#   bash test.sh [REF.gds [NO_NSDM.gds]]
#
# REF is the K reference inverter (default v_base.gds) and must pass; NO_NSDM is
# the same inverter without its nsdm (default v_no_nsdm.gds) and must fail with
# the layers check's advice. Both have the top cell my_inv.
cd "$(dirname "$0")" || exit 2
ref=$(realpath "${1:-v_base.gds}"); bad=$(realpath "${2:-v_no_nsdm.gds}")
mkdir -p results
n=0; pass=0

check_case() {  # check_case NAME WANT_STATUS WANT_TEXT [make variables...]
  local name=$1 want=$2 text=$3 out st; shift 3; n=$((n + 1))
  out=$(make --no-print-directory check "$@" 2>&1); st=$?
  [ "$st" -ne 0 ] && st=1
  printf '%s\n' "$out" > "results/test-$name.txt"
  if [ "$st" = "$want" ] && grep -qF -- "$text" <<<"$out"; then
    pass=$((pass + 1)); echo "ok    $name"
  else
    echo "FAIL  $name: exit $st, wanted $want and the line: $text"
  fi
}

# A cell with nothing but npc, which Magic's GDS reader ignores.
python3 -c '
import klayout.db as db
ly = db.Layout(); ly.dbu = 0.001
c = ly.create_cell("my_inv")
c.shapes(ly.layer(95, 20)).insert(db.Box(0, 0, 1000, 1000))
ly.write("results/npc_only.gds")'

# The reference inverter with one transistor resized, and nothing else changed:
# the nfet's diffusion 0.10 um shorter (W = 0.55 um), and in a second file its
# gate 0.03 um wider (L = 0.18 um). Both are DRC clean and wired as the
# schematic, so netgen says "Circuits match uniquely." and then "Property
# errors were found.". Made from v_base.gds, whatever REF is.
python3 -c '
import klayout.db as db
for name, layer, old, new in (("narrow_nfet", (65, 20), (0.4, 1.3, 2.6, 1.95), (0.4, 1.3, 2.6, 1.85)),
                              ("long_nfet", (66, 20), None, (1.35, 1.05, 1.53, 2.3))):
    ly = db.Layout(); ly.read("v_base.gds")
    shapes = ly.top_cell().shapes(ly.layer(*layer))
    if old:
        hit = [s for s in shapes.each() if s.is_box() and s.dbox == db.DBox(*old)]
        assert len(hit) == 1, name
        shapes.erase(hit[0])
    shapes.insert(db.DBox(*new))
    ly.write("results/%s.gds" % name)'

check_case reference      0 "PASS  DRC 0 and 0, netgen matches" GDS="$ref"
check_case no-nsdm        1 "To fix it, draw nsdm (93/44)" GDS="$bad"
check_case reference-again 0 "PASS  DRC 0 and 0, netgen matches" GDS="$ref"
check_case no-file        1 "There is no file gds/my_inv.gds." GDS=no_such_file.gds
check_case wrong-cell     1 "has no cell named inv_other. Its top cells are: my_inv." GDS="$ref" CELL=inv_other
check_case nothing-read   1 "Magic reads nothing in my_inv" GDS=results/npc_only.gds
check_case no-plugin      1 "needs the klayout-magic-pcells plugin" GDS="$ref" KMP_PY=/no/plugin/here
check_case narrow-nfet    1 "W = 0.55 um, and 0.65 um in the schematic (XM1)" GDS=results/narrow_nfet.gds
check_case long-nfet      1 "L = 0.18 um, and 0.15 um in the schematic (XM1)" GDS=results/long_nfet.gds

echo "kcheck test: $pass of $n passed"
[ "$pass" = "$n" ]
