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

check_case reference      0 "PASS  DRC 0 and 0, netgen matches" GDS="$ref"
check_case no-nsdm        1 "To fix it, draw nsdm (93/44)" GDS="$bad"
check_case reference-again 0 "PASS  DRC 0 and 0, netgen matches" GDS="$ref"
check_case no-file        1 "There is no file gds/my_inv.gds." GDS=no_such_file.gds
check_case wrong-cell     1 "has no cell named inv_other. Its top cells are: my_inv." GDS="$ref" CELL=inv_other
check_case nothing-read   1 "Magic reads nothing in my_inv" GDS=results/npc_only.gds
check_case no-plugin      1 "needs the klayout-magic-pcells plugin" GDS="$ref" KMP_PY=/no/plugin/here

echo "kcheck test: $pass of $n passed"
[ "$pass" = "$n" ]
