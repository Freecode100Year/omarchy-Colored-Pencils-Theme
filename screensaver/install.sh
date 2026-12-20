#!/bin/bash
# Install the Colored Pencils screensaver: it replaces Omarchy's ASCII
# screensaver and keeps the same idle timeout. Omarchy's lock screen is untouched.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="$HOME/.local/share/colored-pencils-screensaver"
config_dir="$HOME/.config/colored-pencils-screensaver"
shell_json="$HOME/.config/omarchy/shell.json"
unit_dir="$HOME/.config/systemd/user"

command -v qs >/dev/null || { echo "Quickshell (qs) is required." >&2; exit 1; }

# Stop a running copy first: Quickshell reloads on file changes and would
# otherwise load the files half-copied.
systemctl --user stop colored-pencils-screensaver.service 2>/dev/null || true

mkdir -p "$dest" "$config_dir" "$unit_dir"
rm -rf "$dest/sprites" "$dest/fonts"
install -m 644 "$here/shell.qml" "$here/background.jpg" "$dest/"
cp -r "$here/sprites" "$here/fonts" "$dest/"

# Take over Omarchy's screensaver timeout, then switch Omarchy's own off so
# the two never draw at once. The previous value is kept for uninstall.sh.
timeout=150
previous=""
if [[ -f $shell_json ]]; then
  previous=$(jq -r '.idle.screensaver // empty' "$shell_json")
  if [[ -f $config_dir/config.json ]]; then
    timeout=$(jq -r '.timeout // 150' "$config_dir/config.json")
    previous=$(jq -r '.omarchyScreensaver // empty' "$config_dir/config.json")
  elif [[ -n $previous && $previous != 0 ]]; then
    timeout=$previous
  fi
  tmp=$(mktemp "$shell_json.XXXXXX")
  jq '.idle.screensaver = 0' "$shell_json" >"$tmp" && mv "$tmp" "$shell_json"
fi
jq -n --argjson t "$timeout" --arg p "$previous" \
  '{timeout: $t} + (if $p == "" then {} else {omarchyScreensaver: ($p | tonumber)} end)' \
  >"$config_dir/config.json"

install -m 644 "$here/colored-pencils-screensaver.service" "$unit_dir/"
systemctl --user daemon-reload
systemctl --user enable --now colored-pencils-screensaver.service

echo "Colored Pencils screensaver installed (starts after ${timeout}s idle)."
echo "Preview it with: CP_SCREENSAVER_PREVIEW=1 qs -p $dest/shell.qml"
