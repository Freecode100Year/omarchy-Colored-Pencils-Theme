#!/bin/bash
# Install (or update) the Colored Pencils startup and shutdown sounds.
#
#   ./install.sh
#
# Adds a systemd user service that plays a sound at login, together with the
# theme's intro video, and one at shutdown. A reinstall keeps your settings,
# including switched off.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="${XDG_DATA_HOME:-$HOME/.local/share}/colored-pencils-sounds"
unit=colored-pencils-sounds.service
unit_dir="$HOME/.config/systemd/user"
bin="$HOME/.local/bin/colored-pencils-sounds"

case ${1:-} in
  "") ;;
  -h | --help) sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0 ;;
  *) echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

command -v pw-play >/dev/null || { echo "Missing: pw-play (sudo pacman -S pipewire-audio)" >&2; exit 1; }
systemctl --user show-environment >/dev/null 2>&1 || { echo "The systemd user session is not reachable (run this from your desktop session)." >&2; exit 1; }
for f in startup.ogg shutdown.ogg colored-pencils-sounds "$unit" uninstall.sh; do
  [[ -f $here/$f ]] || { echo "Incomplete download: sounds/$f is missing." >&2; exit 1; }
done

switched_off=false
[[ -f $unit_dir/$unit ]] && ! systemctl --user is-enabled -q "$unit" 2>/dev/null && switched_off=true

install -Dm 644 -t "$dest" "$here/startup.ogg" "$here/shutdown.ogg"
install -m 755 "$here/uninstall.sh" "$dest/"
install -Dm 755 "$here/colored-pencils-sounds" "$bin"
install -Dm 644 "$here/$unit" "$unit_dir/$unit"
systemctl --user daemon-reload

if $switched_off; then
  echo "Colored Pencils sounds updated; they stay switched off (colored-pencils-sounds enable)."
else
  systemctl --user enable -q "$unit"
  echo "Colored Pencils sounds installed: they start with your next login."
fi
echo "Listen now: $bin play startup"
