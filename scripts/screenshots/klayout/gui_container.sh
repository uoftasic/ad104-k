#!/bin/bash
# Host side of the XFCE rig: one container running the student desktop (Xvfb and
# XFCE with the image's own settings, 1280 x 800), which g.sh then drives one step
# at a time. From the re-spike (ad104-split/spike/k061/exp/gui_container.sh).
#
#   RIG_WS=WS RIG_OUT=OUT RIG_DISPLAY=:71 scripts/screenshots/klayout/gui_container.sh &
#
# It runs until OUT/STOP exists (g.sh stop makes it), until GUI_SECS have passed,
# or until RIG_TIMEOUT kills the container; then the desktop, KLayout and Magic are
# stopped and the container is removed. Start it in the background, wait for
# OUT/READY (g.sh ready), and drive it with g.sh.
#
# Environment (host):
#   RIG_WS       workspace folder, mounted at /w: env.sh and the plugin (make_ws.sh
#                makes one), and work/ with the course files KLayout opens (required)
#   RIG_OUT      folder for the shots and logs, mounted at /out (required)
#   RIG_DISPLAY  X display, with its colon (default :70); also names the container
#   RIG_GEOM     screen size (default 1280x800, the workbench's start_vnc.sh size)
#   RIG_NAME     container name (default kgui-<display number>)
#   GUI_SECS     how long the desktop stays up (default 3500)
#   RIG_TIMEOUT  hard limit for the container in seconds (default 3700)
#   RIG_IMAGE    default asic-edu/gui-rig:2026.08
#
# The container takes 2 CPUs and 3 GB. On a machine with container slots, run this
# script under the slot wrapper, which then holds a slot until the container ends.
set -u
here=$(cd "$(dirname "$0")" && pwd)
: "${RIG_WS:?set RIG_WS to a workspace folder (make_ws.sh makes one)}"
: "${RIG_OUT:?set RIG_OUT to a folder for the shots and logs}"
d=${RIG_DISPLAY:-:70}
name=${RIG_NAME:-kgui-${d#:}}
ws=$(cd "$RIG_WS" && pwd)
mkdir -p "$RIG_OUT/logs"; out=$(cd "$RIG_OUT" && pwd)
rm -f "$out/STOP" "$out/READY"
trap 'docker kill "$name" >/dev/null 2>&1 || true' EXIT INT TERM
timeout "${RIG_TIMEOUT:-3700}" docker run --rm --name "$name" --cpus 2 --memory 3g --shm-size=1g \
  --user "$(id -u):$(id -g)" -v "$ws":/w -v "$here":/rig:ro -v "$out":/out -w /w \
  -e RIG_DISPLAY="$d" -e RIG_GEOM="${RIG_GEOM:-1280x800}" -e GUI_SECS="${GUI_SECS:-3500}" \
  "${RIG_IMAGE:-asic-edu/gui-rig:2026.08}" --skip bash /rig/gui_desktop.sh > "$out/logs/gui_container.log" 2>&1
echo "gui container $name exit $?"
