#!/bin/bash
# Container side of the XFCE rig: (re)start KLayout on the desktop from the
# current folder, the way a student starts it from a lab folder.
#
#   kl.sh FILE [ARGS...]        runs klayout -e -n sky130A FILE ARGS...
#
# g.sh kl calls it; a steps file calls it as  sh /rig/kl.sh gds/my_inv.gds
# KLayout's output goes to $RIG_OUT/logs/klayout-<file>.log, and its start time to
# $RIG_OUT/logs/klayout.t0, which the rig's since step reads.
set -u
f=${1:?usage: kl.sh FILE [klayout args]}; shift
if pkill -x klayout 2>/dev/null; then sleep 1; pkill -9 -x klayout 2>/dev/null; sleep 0.5; fi
L=${RIG_OUT:-/out}/logs; mkdir -p "$L"
date +%s.%N > "$L/klayout.t0"
setsid nohup klayout -e -n sky130A "$f" "$@" > "$L/klayout-$(basename "$f" .gds).log" 2>&1 < /dev/null &
sleep 0.3
echo "klayout started on $f in $PWD"
