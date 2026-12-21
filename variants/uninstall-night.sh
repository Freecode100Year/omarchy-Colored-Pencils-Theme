#!/bin/bash
# Remove Colored Pencils Night. If it is the current theme, switch back to the
# light Colored Pencils theme first (or tell you to pick another one).
set -euo pipefail
dest="$HOME/.config/omarchy/themes/colored-pencils-night"
[[ -d $dest ]] || { echo "Colored Pencils Night is not installed."; exit 0; }
current=$(cat "$HOME/.local/state/omarchy/current/theme.name" 2>/dev/null || true)
if [[ $current == colored-pencils-night ]]; then
  light=$(find "$HOME/.config/omarchy/themes" -maxdepth 1 -name 'colored-pencils*' ! -name 'colored-pencils-night' -printf '%f\n' | head -1)
  if [[ -n $light ]] && command -v omarchy-theme-set >/dev/null; then
    omarchy-theme-set "$light"
    echo "Switched back to $light."
  else
    echo "Colored Pencils Night is the current theme; switch to another theme first." >&2
    exit 1
  fi
fi
rm -rf "$dest"
echo "Colored Pencils Night removed."
