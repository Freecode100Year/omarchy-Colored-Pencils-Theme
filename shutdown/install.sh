#!/bin/bash
# Install (or update) the Colored Pencils shutdown animation, a plugin for the
# Omarchy shell.
#
#   ./install.sh
#
# A reinstall keeps it switched off if you had switched it off.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
id=colored-pencils.shutdown
plugins="$HOME/.config/omarchy/plugins"
dest="$plugins/$id"

case ${1:-} in
  "") ;;
  -h | --help) sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0 ;;
  *) echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

for c in omarchy-shell omarchy-plugin-enable setpriv systemd-inhibit gdbus; do
  command -v "$c" >/dev/null || { echo "Missing: $c (this needs Omarchy 4)" >&2; exit 1; }
done
for f in manifest.json Service.qml Vortex.qml vortex.frag.qsb logo.png; do
  [[ -f $here/plugin/$f ]] || { echo "Incomplete download: shutdown/plugin/$f is missing." >&2; exit 1; }
done
omarchy-shell shell ping >/dev/null 2>&1 || { echo "The Omarchy shell is not running (run this from your desktop session)." >&2; exit 1; }

update=false
[[ -f $dest/manifest.json ]] && update=true
mkdir -p "$dest"
install -m 644 "$here"/plugin/{logo.png,Vortex.qml,vortex.frag.qsb,Service.qml,manifest.json} "$dest/"

if $update; then
  omarchy-shell shell reloadPlugins >/dev/null
  echo "Colored Pencils shutdown animation updated."
else
  omarchy-shell shell rescanPlugins >/dev/null
  for ((i = 0; ; i++)); do
    omarchy-plugin-enable "$id" 2>/dev/null && break
    ((i < 20)) || { echo "The shell did not pick the plugin up. Try: omarchy plugin enable $id" >&2; exit 1; }
    sleep 0.25
  done
  echo "Colored Pencils shutdown animation installed."
fi
echo "Watch it now: omarchy-shell colored-pencils-shutdown preview"
