#!/bin/bash
# Container side of the XFCE rig, started by gui_container.sh. It runs the
# student desktop as spike/xfce/xfce-check.sh did: Xvfb, then startxfce4 with the
# image's own /headless/.config/xfce4 settings, at RIG_GEOM on RIG_DISPLAY.
# KLayout is started and driven from the host with g.sh (docker exec). The
# session ends when /out/STOP exists or after GUI_SECS seconds, and everything it
# started is killed then. From the re-spike (ad104-split/spike/k061/exp/).
set -u
export DISPLAY=${RIG_DISPLAY:-:70}
GEOM=${RIG_GEOM:-1280x800}
L=/out/logs; mkdir -p $L
cleanup() {
  pkill -9 -x klayout 2>/dev/null; pkill -x xfce4-session 2>/dev/null; pkill -x xfwm4 2>/dev/null
  pkill -x xfce4-panel 2>/dev/null; pkill -x xfdesktop 2>/dev/null; pkill -x xfsettingsd 2>/dev/null
  pkill -f magic 2>/dev/null; sleep 1; [ -n "${XVFB:-}" ] && kill $XVFB 2>/dev/null
  echo "gui_desktop: stopped $(date +%T)"
}
trap cleanup EXIT
Xvfb "$DISPLAY" -screen 0 "${GEOM}x24" -nolisten tcp > $L/xvfb.log 2>&1 & XVFB=$!
for _ in $(seq 1 50); do xdpyinfo >/dev/null 2>&1 && break; sleep 0.1; done
xset s off 2>/dev/null; xset -dpms 2>/dev/null; xset s noblank 2>/dev/null
startxfce4 > $L/xfce.log 2>&1 &
for i in $(seq 1 60); do pgrep -x xfwm4 >/dev/null && pgrep -x xfce4-panel >/dev/null && break; sleep 1; done
sleep 5
{
  echo "screen $GEOM on $DISPLAY; wm: $(wmctrl -m 2>/dev/null | head -1) (up after ${i}s)"
  echo "work area: $(xprop -root _NET_WORKAREA | sed 's/.*= //')"
  echo "xfwm4: easy_click=$(xfconf-query -c xfwm4 -p /general/easy_click 2>/dev/null) placement_mode=$(xfconf-query -c xfwm4 -p /general/placement_mode 2>/dev/null) double_click_action=$(xfconf-query -c xfwm4 -p /general/double_click_action 2>/dev/null) focus=$(xfconf-query -c xfwm4 -p /general/click_to_focus 2>/dev/null)"
} | tee $L/desktop.txt
echo READY > /out/READY
end=$(( $(date +%s) + ${GUI_SECS:-3500} ))
while [ ! -f /out/STOP ] && [ "$(date +%s)" -lt $end ]; do sleep 2; done
