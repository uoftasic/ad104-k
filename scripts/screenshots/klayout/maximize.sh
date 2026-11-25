#!/bin/bash
# Container side of the XFCE rig: maximise a window, as a student does by
# double-clicking its title bar (xfwm4's double_click_action is maximize), and
# wait until it fills the screen.
#
#   maximize.sh REGEX       the first visible window whose title matches REGEX
#
# From a steps file:  sh /rig/maximize.sh '^KLayout 0\.30'
# It asks xfwm4 through wmctrl rather than clicking, because xdotool reports
# KLayout's client area 29 px below where xfwm4 draws it, so a click aimed from
# the reported geometry can miss the title bar. The result is the same window.
set -u
re=${1:?usage: maximize.sh REGEX}
w=$(xdotool search --onlyvisible --name "$re" 2>/dev/null | head -1)
[ -n "$w" ] || { echo "maximize.sh: no visible window /$re/" >&2; exit 1; }
wmctrl -i -r "$w" -b add,maximized_vert,maximized_horz
sw=${RIG_GEOM:-1280x800}; sw=${sw%x*}
for _ in $(seq 1 40); do
  sleep 0.25
  eval "$(xdotool getwindowgeometry --shell "$w")"
  if [ "$WIDTH" -ge $(( sw - 20 )) ]; then echo "maximize.sh: ${WIDTH}x$HEIGHT"; exit 0; fi
done
echo "maximize.sh: /$re/ is still ${WIDTH}x$HEIGHT" >&2; exit 1
