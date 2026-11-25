#!/bin/bash
# Host side of the XFCE rig: one step in the container that gui_container.sh
# started. From the re-spike (ad104-split/spike/k061/exp/g.sh).
#
#   g.sh ready [S]          wait up to S seconds (default 300) for the desktop
#   g.sh kl FILE [ARGS...]  (re)start KLayout in RIG_CWD: klayout -e -n sky130A FILE ARGS...
#   g.sh sh 'CMD'           a shell command in the container, in RIG_CWD, with env.sh
#                           sourced and DISPLAY set (make, ls, cat ...)
#   g.sh steps FILE         run a steps file kept in scripts/screenshots/klayout/
#   g.sh geo REGEX          client geometry and frame extents of the visible windows
#                           whose titles match REGEX
#   g.sh stop               end the session; the container then removes itself
#   g.sh STEP ARGS...       one step of the rig's step language (README.md): shot,
#                           shotwin, crop, click, dclick, key, type, wait, windows ...
#
# Environment (host): RIG_DISPLAY and RIG_NAME as given to gui_container.sh;
# RIG_GEOM (default 1280x800); RIG_CWD, the folder in the container where KLayout
# starts and sh runs (default /w/work). Shots go to /out, the RIG_OUT folder.
# The exit status is the step's.
set -u -o pipefail
here=$(cd "$(dirname "$0")" && pwd)
d=${RIG_DISPLAY:-:70}
name=${RIG_NAME:-kgui-${d#:}}
E=". /w/env.sh; export DISPLAY=$d RIG_DISPLAY=$d RIG_GEOM=${RIG_GEOM:-1280x800} RIG_OUT=/out; cd ${RIG_CWD:-/w/work}"
run() { docker exec "$name" bash -lc "$E; $1" 2>&1 | sed '/^\[INFO\]/d'; }
quote() { local q="" a; for a in "$@"; do q="$q '${a//\'/\'\\\'\'}'"; done; printf '%s' "$q"; }
case "${1:-}" in
  "") sed -n '2,24p' "$0"; exit 2 ;;
  ready)
    for _ in $(seq 1 "${2:-300}"); do
      docker exec "$name" test -f /out/READY 2>/dev/null && { docker exec "$name" cat /out/logs/desktop.txt; exit 0; }
      sleep 1
    done
    echo "g.sh: the desktop in $name is not up" >&2; exit 1 ;;
  kl) shift; run "/rig/kl.sh$(quote "$@")" ;;
  sh) shift; run "$*" ;;
  steps)
    p=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
    case "$p" in
      "$here"/*) run "/rig/rig.sh steps '/rig/${p#"$here"/}'" ;;
      *) echo "g.sh: $2 is not under $here, so the container cannot see it" >&2; exit 2 ;;
    esac ;;
  geo) run "for w in \$(xdotool search --onlyvisible --name '$2'); do eval \$(xdotool getwindowgeometry --shell \$w); echo \"\$w '\$(xdotool getwindowname \$w)' client \$X,\$Y \${WIDTH}x\$HEIGHT frame(l,r,t,b) \$(xprop -id \$w _NET_FRAME_EXTENTS | sed 's/.*= //')\"; done" ;;
  stop) docker exec "$name" touch /out/STOP && echo "g.sh: stopping $name" ;;
  *) run "/rig/rig.sh$(quote "$@")" ;;
esac
