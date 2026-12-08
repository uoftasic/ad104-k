#!/bin/bash
# Make a workspace folder for the KLayout rigs (RIG_WS): env.sh from this folder,
# a git archive of the klayout-magic-pcells plugin at one tag, and the
# PLUGIN_VERSION file that records it, laid out as the re-spike's
# ad104-split/spike/k061/ was:
#
#   WS/env.sh
#   WS/workspace-klayout/PLUGIN_VERSION
#   WS/workspace-klayout/salt/klayout-magic-pcells/    (git archive TAG)
#   WS/work/                                          (copy the course files here)
#
#   make_ws.sh WS PLUGIN_CLONE [TAG]       TAG defaults to v0.6.5
#
# The plugin's clone is only read (git archive), never checked out.
set -euo pipefail
[ $# -ge 2 ] || { sed -n '2,14p' "$0"; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
ws=$1; repo=$(cd "$2" && pwd); tag=${3:-v0.6.5}
[ -e "$ws" ] && { echo "make_ws.sh: $ws already exists; give a new folder" >&2; exit 2; }
commit=$(git -C "$repo" rev-parse "$tag^{commit}")
tagobj=$(git -C "$repo" rev-parse "$tag")
dest="$ws/workspace-klayout/salt/klayout-magic-pcells"
mkdir -p "$dest" "$ws/work"
git -C "$repo" archive "$tag" | tar -x -C "$dest"
printf 'tag %s\ncommit %s\ntag-object %s\nsource %s (git archive %s)\n' \
  "$tag" "$commit" "$tagobj" "$repo" "$tag" > "$ws/workspace-klayout/PLUGIN_VERSION"
cp "$here/env.sh" "$ws/env.sh"
echo "made $ws: plugin $tag ($commit), grain.xml version $(sed -n 's:.*<version>\(.*\)</version>.*:\1:p' "$dest/grain.xml")"
