# Goes into the rig's workspace folder (RIG_WS) as env.sh. Both rigs source it in
# the container, where that folder is mounted at /w. It stands in for what the
# workspace's common/.designinit sets for students, with /w in place of
# /foss/designs. It is the re-spike's env.sh (ad104-split/spike/k061/env.sh) with
# KMP_DRC_MODE added, as in the workspace.
#
# The order matters: sak-pdk-script.sh resets KLAYOUT_PATH, so the PDK switch
# comes first and the plugin's folder is appended after it.
_f=$-; set +eu; . sak-pdk-script.sh sky130A >/dev/null 2>&1 || true
case "$_f" in *e*) set -e;; esac; case "$_f" in *u*) set -u;; esac; unset _f
export PDK=sky130A
# KLayout loads the Salt packages under salt/ of each KLAYOUT_PATH entry. The
# plugin is in /w/workspace-klayout/salt/klayout-magic-pcells; the workspace keeps
# it in /foss/designs/klayout/salt/klayout-magic-pcells.
case ":${KLAYOUT_PATH:-}:" in
  *":/w/workspace-klayout:"*) ;;
  *) export KLAYOUT_PATH="${KLAYOUT_PATH:+${KLAYOUT_PATH}:}/w/workspace-klayout" ;;
esac
export KMP_PDKS=sky130A
export KMP_CACHE_DIR=${KMP_CACHE_DIR:-/w/.cache/klayout-magic-pcells}
# Run Magic DRC checks the flattened layout unless the dialog's Mode says
# otherwise; AD104-K's pages expect Flat.
export KMP_DRC_MODE=flat
# The plugin's command line (python3 -m klayout_magic_pcells ...) and the labs'
# make, which run it with PYTHONPATH=$KMP_PY. The labs default to the
# workspace's copy, so the rig has to say where its copy is.
export KMP_PY=/w/workspace-klayout/salt/klayout-magic-pcells/python
